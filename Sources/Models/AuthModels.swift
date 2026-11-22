import Foundation

// MARK: - User Model
struct User: Codable, Equatable, Identifiable {
    let id: String
    let email: String
    let name: String
    let phone: String?
    let dateOfBirth: Date?
    let gender: Gender?
    let profileImageURL: String?
    let isEmailVerified: Bool
    let isPhoneVerified: Bool
    let subscriptionTier: SubscriptionTier
    let createdAt: Date
    let updatedAt: Date

    enum Gender: String, Codable, CaseIterable {
        case male, female, other
    }

    enum SubscriptionTier: String, Codable, CaseIterable {
        case free, basic, premium, pro
    }
}

// MARK: - AuthError
enum AuthError: LocalizedError {
    case invalidEmail
    case weakPassword
    case emailAlreadyExists
    case invalidCredentials
    case accountDisabled
    case rateLimited
    case networkError(String)
    case serverError(Int, String)
    case tokenExpired
    case unauthorized
    case unknown(String)
    case decodingError(String)

    var errorDescription: String? {
        switch self {
        case .invalidEmail: return "Invalid email address"
        case .weakPassword: return "Password must be at least 8 characters"
        case .emailAlreadyExists: return "Email already registered"
        case .invalidCredentials: return "Invalid email or password"
        case .accountDisabled: return "Account has been disabled"
        case .rateLimited: return "Too many attempts. Try again later."
        case .networkError(let msg): return msg
        case .serverError(let code, let msg): return "Server error (\(code)): \(msg)"
        case .tokenExpired: return "Session expired. Please login again."
        case .unauthorized: return "Unauthorized access"
        case .unknown(let msg): return msg
        case .decodingError(let msg): return "Failed to parse response: \(msg)"
        }
    }
}