# AstroTalk

Vedic astrology iOS app built with SwiftUI, Firebase Auth, and Firestore.

## Features

- **Authentication** — Login, signup, forgot password via Firebase Auth
- **Secure storage** — Native iOS Keychain (no external dependencies)
- **Local data** — SwiftData for kundalis, user profiles, prediction history, reminders
- **AI interpretations** — NVIDIA NIM API integration (native URLSession, no Alamofire)
- **Design system** — Warm gold/orange/cream theme with SwiftUI

## Project Structure

```
AstroTalk/
├── Package.swift              # SwiftPM manifest (Firebase only)
├── Info.plist                 # App configuration
├── Sources/
│   ├── App/
│   │   └── AstroTalkApp.swift # App entry point + placeholder views
│   ├── Models/
│   │   └── AuthModels.swift   # User, AuthError models
│   ├── Services/
│   │   ├── FirebaseService.swift   # Firebase Auth + Firestore
│   │   ├── KeychainService.swift   # Native iOS Keychain
│   │   ├── NIMAPIClient.swift      # NVIDIA NIM API client
│   │   └── StorageService.swift    # SwiftData local persistence
│   ├── UI/
│   │   └── DesignSystem.swift      # Colors, cards, buttons, info pills
│   └── ViewModels/
│       └── AuthViewModel.swift     # Auth state management
```

## Requirements

- iOS 17+
- Xcode 15+
- Swift 5.9+

## Setup

1. Clone the repo
2. Open `Package.swift` in Xcode or run:
   ```bash
   swift package resolve
   swift build
   ```
3. Add your `GoogleService-Info.plist` from Firebase Console
4. Set your `NIM_API_KEY` environment variable for AI features

## Firebase Setup

1. Create a project at [Firebase Console](https://console.firebase.google.com)
2. Enable Authentication (Email/Password)
3. Enable Cloud Firestore (test mode)
4. Download `GoogleService-Info.plist` and add to the project

## License

MIT License