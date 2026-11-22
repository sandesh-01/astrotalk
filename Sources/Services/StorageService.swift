import SwiftData
import SwiftUI

@MainActor
final class StorageService: ObservableObject {
    static let shared = StorageService()
    private let modelContainer: ModelContainer
    private let modelContext: ModelContext
    private let userDefaults = UserDefaults.standard

    private init() {
        let schema = Schema([SavedKundali.self, UserProfile.self, PredictionHistory.self, Reminder.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        self.modelContainer = try! ModelContainer(for: schema, configurations: [config])
        self.modelContext = modelContainer.mainContext
    }

    var hasSeenOnboarding: Bool {
        get { userDefaults.bool(forKey: "onboarding") }
        set { userDefaults.set(newValue, forKey: "onboarding") }
    }
    var appTheme: String {
        get { userDefaults.string(forKey: "theme") ?? "light" }
        set { userDefaults.set(newValue, forKey: "theme") }
    }

    func saveContext() { try? modelContext.save() }

    func deleteAllData() {
        try? modelContext.delete(model: SavedKundali.self)
        try? modelContext.delete(model: UserProfile.self)
        try? modelContext.delete(model: PredictionHistory.self)
        try? modelContext.delete(model: Reminder.self)
        saveContext()
    }
}

// MARK: - Data Models

@Model
final class SavedKundali {
    @Attribute(.unique) var id: UUID
    var name: String
    var birthDataJSON: String
    var kundaliJSON: String
    var createdAt: Date
    var isFavorite: Bool

    init(id: UUID = UUID(), name: String, birthDataJSON: String, kundaliJSON: String, createdAt: Date = Date(), isFavorite: Bool = false) {
        self.id = id
        self.name = name
        self.birthDataJSON = birthDataJSON
        self.kundaliJSON = kundaliJSON
        self.createdAt = createdAt
        self.isFavorite = isFavorite
    }
}

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var name: String
    var email: String
    var phone: String?
    var subscriptionTier: String
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID = UUID(), name: String, email: String, phone: String? = nil, subscriptionTier: String = "free", createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.name = name
        self.email = email
        self.phone = phone
        self.subscriptionTier = subscriptionTier
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

@Model
final class PredictionHistory {
    @Attribute(.unique) var id: UUID
    var kundaliName: String
    var predictionType: String
    var predictionText: String
    var generatedAt: Date

    init(id: UUID = UUID(), kundaliName: String, predictionType: String, predictionText: String, generatedAt: Date = Date()) {
        self.id = id
        self.kundaliName = kundaliName
        self.predictionType = predictionType
        self.predictionText = predictionText
        self.generatedAt = generatedAt
    }
}

@Model
final class Reminder {
    @Attribute(.unique) var id: UUID
    var title: String
    var time: Date
    var isEnabled: Bool
    var repeatDaily: Bool

    init(id: UUID = UUID(), title: String, time: Date, isEnabled: Bool = true, repeatDaily: Bool = true) {
        self.id = id
        self.title = title
        self.time = time
        self.isEnabled = isEnabled
        self.repeatDaily = repeatDaily
    }
}