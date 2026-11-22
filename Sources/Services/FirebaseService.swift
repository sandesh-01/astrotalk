import Foundation
import FirebaseAuth
import FirebaseFirestore
import SwiftUI

@MainActor
final class FirebaseService: ObservableObject {
    static let shared = FirebaseService()

    let auth = Auth.auth()
    let db = Firestore.firestore()

    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    @Published var isLoading: Bool = false
    @Published var error: AuthError?
    @Published var showingError: Bool = false

    private init() {
        self.isAuthenticated = auth.currentUser != nil
        if let firebaseUser = auth.currentUser {
            Task { await loadUserProfile(uid: firebaseUser.uid) }
        }
    }

    func login(email: String, password: String) async -> Result<User, AuthError> {
        guard validateEmail(email) else {
            let err = AuthError.invalidEmail
            self.error = err; self.showingError = true
            return .failure(err)
        }
        isLoading = true; defer { isLoading = false }
        do {
            let result = try await auth.signIn(withEmail: email.lowercased(), password: password)
            await loadUserProfile(uid: result.user.uid)
            if let user = self.currentUser {
                self.isAuthenticated = true; self.error = nil; self.showingError = false
                return .success(user)
            } else {
                let err = AuthError.unknown("Failed to load user profile")
                self.error = err; self.showingError = true
                return .failure(err)
            }
        } catch let error as NSError {
            let authError = mapFirebaseError(error)
            self.error = authError; self.showingError = true
            return .failure(authError)
        } catch {
            let authError = AuthError.networkError(error.localizedDescription)
            self.error = authError; self.showingError = true
            return .failure(authError)
        }
    }

    func signup(email: String, password: String, name: String, phone: String? = nil,
                dateOfBirth: Date? = nil, gender: User.Gender? = nil,
                termsAccepted: Bool, privacyPolicyAccepted: Bool,
                marketingConsent: Bool, dataProcessingConsent: Bool) async -> Result<User, AuthError> {
        guard validateEmail(email) else {
            let err = AuthError.invalidEmail
            self.error = err; self.showingError = true
            return .failure(err)
        }
        guard !password.isEmpty, password.count >= 8 else {
            let err = AuthError.weakPassword
            self.error = err; self.showingError = true
            return .failure(err)
        }
        guard termsAccepted && privacyPolicyAccepted && dataProcessingConsent else {
            let err = AuthError.unknown("Please accept all required consents")
            self.error = err; self.showingError = true
            return .failure(err)
        }
        isLoading = true; defer { isLoading = false }
        do {
            let result = try await auth.createUser(withEmail: email.lowercased(), password: password)
            let user = User(
                id: result.user.uid,
                email: email.lowercased(),
                name: name,
                phone: phone,
                dateOfBirth: dateOfBirth,
                gender: gender,
                profileImageURL: nil,
                isEmailVerified: false,
                isPhoneVerified: false,
                subscriptionTier: .free,
                createdAt: Date(),
                updatedAt: Date()
            )
            try await saveUserProfile(user)
            self.currentUser = user
            self.isAuthenticated = true; self.error = nil; self.showingError = false
            return .success(user)
        } catch let error as NSError {
            let authError = mapFirebaseError(error)
            self.error = authError; self.showingError = true
            return .failure(authError)
        } catch {
            let authError = AuthError.networkError(error.localizedDescription)
            self.error = authError; self.showingError = true
            return .failure(authError)
        }
    }

    func logout() async {
        isLoading = true
        do {
            try auth.signOut()
            self.currentUser = nil
            self.isAuthenticated = false
            self.error = nil; self.showingError = false
        } catch {
            let authError = AuthError.networkError(error.localizedDescription)
            self.error = authError; self.showingError = true
        }
        isLoading = false
    }

    func resetPassword(email: String) async -> Result<Void, AuthError> {
        do {
            try await auth.sendPasswordReset(withEmail: email)
            return .success(())
        } catch let error as NSError {
            return .failure(mapFirebaseError(error))
        } catch {
            return .failure(AuthError.networkError(error.localizedDescription))
        }
    }

    private func loadUserProfile(uid: String) async {
        do {
            let doc = try await db.collection("users").document(uid).getDocument()
            if let data = doc.data(), doc.exists {
                self.currentUser = try parseUser(from: data, id: uid)
            }
        } catch { print("Failed to load user profile: \(error)") }
    }

    private func saveUserProfile(_ user: User) async throws {
        let data: [String: Any] = [
            "email": user.email, "name": user.name,
            "phone": user.phone ?? NSNull(),
            "dateOfBirth": user.dateOfBirth ?? NSNull(),
            "gender": user.gender?.rawValue ?? NSNull(),
            "profileImageURL": user.profileImageURL ?? NSNull(),
            "isEmailVerified": user.isEmailVerified,
            "isPhoneVerified": user.isPhoneVerified,
            "subscriptionTier": user.subscriptionTier.rawValue,
            "createdAt": user.createdAt, "updatedAt": user.updatedAt
        ]
        try await db.collection("users").document(user.id).setData(data, merge: true)
    }

    private func parseUser(from data: [String: Any], id: String) throws -> User {
        let email = data["email"] as? String ?? ""
        let name = data["name"] as? String ?? ""
        let phone = data["phone"] as? String
        let dob = (data["dateOfBirth"] as? Timestamp)?.dateValue()
        let genderRaw = data["gender"] as? String
        let gender = genderRaw.flatMap { User.Gender(rawValue: $0) }
        let profileImageURL = data["profileImageURL"] as? String
        let isEmailVerified = data["isEmailVerified"] as? Bool ?? false
        let isPhoneVerified = data["isPhoneVerified"] as? Bool ?? false
        let tierRaw = data["subscriptionTier"] as? String ?? "free"
        let tier = User.SubscriptionTier(rawValue: tierRaw) ?? .free
        let createdAt = (data["createdAt"] as? Timestamp)?.dateValue() ?? Date()
        let updatedAt = (data["updatedAt"] as? Timestamp)?.dateValue() ?? Date()
        return User(
            id: id, email: email, name: name, phone: phone,
            dateOfBirth: dob, gender: gender, profileImageURL: profileImageURL,
            isEmailVerified: isEmailVerified, isPhoneVerified: isPhoneVerified,
            subscriptionTier: tier, createdAt: createdAt, updatedAt: updatedAt
        )
    }

    private func validateEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        let predicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return predicate.evaluate(with: email)
    }

    private func mapFirebaseError(_ error: NSError) -> AuthError {
        guard let errorCode = AuthErrorCode.Code(rawValue: error.code) else {
            return .unknown(error.localizedDescription)
        }
        switch errorCode {
        case .invalidEmail: return .invalidEmail
        case .weakPassword: return .weakPassword
        case .emailAlreadyInUse: return .emailAlreadyExists
        case .wrongPassword, .invalidCredential: return .invalidCredentials
        case .userNotFound: return .invalidCredentials
        case .userDisabled: return .accountDisabled
        case .tooManyRequests: return .rateLimited
        case .networkError: return .networkError("Network error. Please check your connection.")
        case .userTokenExpired: return .tokenExpired
        case .requiresRecentLogin: return .unauthorized
        default: return .unknown(error.localizedDescription)
        }
    }
}