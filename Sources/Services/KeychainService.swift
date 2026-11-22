import Foundation
import Security

final class KeychainService {
    static let shared = KeychainService()

    private enum Keys {
        static let accessToken = "com.app.accessToken"
        static let refreshToken = "com.app.refreshToken"
        static let tokenExpiry = "com.app.tokenExpiry"
        static let userEmail = "com.app.userEmail"
        static let userID = "com.app.userID"
    }

    private init() {}

    private func query(forKey key: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecAttrService as String: "com.app"
        ]
    }

    private func set(_ value: String, forKey key: String) {
        let data = value.data(using: .utf8)!
        var query = query(forKey: key)
        SecItemDelete(query as CFDictionary)
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(query as CFDictionary, nil)
    }

    private func get(forKey key: String) -> String? {
        var query = query(forKey: key)
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        query[kSecReturnAttributes as String] = true
        query[kSecReturnData as String] = true
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecSuccess,
           let existingItem = item as? [String: Any],
           let data = existingItem[kSecValueData as String] as? Data,
           let value = String(data: data, encoding: .utf8) {
            return value
        }
        return nil
    }

    private func remove(forKey key: String) {
        SecItemDelete(query(forKey: key) as CFDictionary)
    }

    var accessToken: String? {
        get { get(forKey: Keys.accessToken) }
        set { if let v = newValue { set(v, forKey: Keys.accessToken) } else { remove(forKey: Keys.accessToken) } }
    }

    var refreshToken: String? {
        get { get(forKey: Keys.refreshToken) }
        set { if let v = newValue { set(v, forKey: Keys.refreshToken) } else { remove(forKey: Keys.refreshToken) } }
    }

    var tokenExpiry: Date? {
        get { get(forKey: Keys.tokenExpiry).flatMap { Date(timeIntervalSince1970: Double($0) ?? 0) } }
        set { if let v = newValue { set(String(v.timeIntervalSince1970), forKey: Keys.tokenExpiry) } else { remove(forKey: Keys.tokenExpiry) } }
    }

    var userEmail: String? {
        get { get(forKey: Keys.userEmail) }
        set { if let v = newValue { set(v, forKey: Keys.userEmail) } else { remove(forKey: Keys.userEmail) } }
    }

    var userID: String? {
        get { get(forKey: Keys.userID) }
        set { if let v = newValue { set(v, forKey: Keys.userID) } else { remove(forKey: Keys.userID) } }
    }

    func clearAll() {
        accessToken = nil
        refreshToken = nil
        tokenExpiry = nil
        userEmail = nil
        userID = nil
    }
}

struct TokenPair {
    let accessToken: String
    let refreshToken: String?
    let expiresAt: Date
}