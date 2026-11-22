import SwiftUI
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    @Published var isLoading: Bool = false
    @Published var error: AuthError?
    @Published var showingError: Bool = false
    @Published var authFlow: AuthFlow = .login

    enum AuthFlow {
        case login
        case signup
        case forgotPassword
        case verifyEmail
    }

    @Published var loginEmail = ""
    @Published var loginPassword = ""
    @Published var signupName = ""
    @Published var signupEmail = ""
    @Published var signupPassword = ""
    @Published var signupConfirmPassword = ""
    @Published var signupPhone = ""
    @Published var termsAccepted = false
    @Published var privacyAccepted = false
    @Published var marketingConsent = false
    @Published var dataProcessingConsent = false

    private let firebase = FirebaseService.shared

    init() {
        self.isAuthenticated = firebase.isAuthenticated
        self.currentUser = firebase.currentUser
    }

    func login() async {
        guard validateLoginForm() else { return }
        isLoading = true
        error = nil

        let result = await firebase.login(email: loginEmail, password: loginPassword)
        isLoading = false

        switch result {
        case .success(let user):
            self.currentUser = user
            self.isAuthenticated = true
            authFlow = .login
        case .failure(let err):
            self.error = err
            self.showingError = true
        }
    }

    func signup() async {
        guard validateSignupForm() else { return }
        isLoading = true
        error = nil

        let result = await firebase.signup(
            email: signupEmail,
            password: signupPassword,
            name: signupName,
            phone: signupPhone.isEmpty ? nil : signupPhone,
            dateOfBirth: nil,
            gender: nil,
            termsAccepted: termsAccepted,
            privacyPolicyAccepted: privacyAccepted,
            marketingConsent: marketingConsent,
            dataProcessingConsent: dataProcessingConsent
        )
        isLoading = false

        switch result {
        case .success(let user):
            self.currentUser = user
            self.isAuthenticated = true
            authFlow = .login
        case .failure(let err):
            self.error = err
            self.showingError = true
        }
    }

    func logout() async {
        await firebase.logout()
        self.currentUser = nil
        self.isAuthenticated = false
        authFlow = .login
    }

    func resetPassword(email: String) async -> Result<Void, AuthError> {
        return await firebase.resetPassword(email: email)
    }

    private func validateLoginForm() -> Bool {
        if loginEmail.isEmpty || loginPassword.isEmpty {
            error = .unknown("Please fill in all fields")
            showingError = true
            return false
        }
        if !validateEmail(loginEmail) {
            error = .invalidEmail
            showingError = true
            return false
        }
        return true
    }

    private func validateSignupForm() -> Bool {
        if signupName.isEmpty || signupEmail.isEmpty || signupPassword.isEmpty || signupConfirmPassword.isEmpty {
            error = .unknown("Please fill in all required fields")
            showingError = true
            return false
        }
        if !validateEmail(signupEmail) {
            error = .invalidEmail
            showingError = true
            return false
        }
        if signupPassword != signupConfirmPassword {
            error = .unknown("Passwords don't match")
            showingError = true
            return false
        }
        if !termsAccepted || !privacyAccepted || !dataProcessingConsent {
            error = .unknown("Please accept all required consents")
            showingError = true
            return false
        }
        return true
    }

    private func validateEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        let predicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return predicate.evaluate(with: email)
    }

    func clearError() {
        self.error = nil
        self.showingError = false
    }
}