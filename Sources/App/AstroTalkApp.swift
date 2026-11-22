import SwiftUI

@main
struct AstroTalkApp: App {
    @StateObject private var authVM = AuthViewModel()
    @StateObject private var storage = StorageService.shared

    var body: some Scene {
        WindowGroup {
            AuthWrapperView()
                .environmentObject(authVM)
                .environmentObject(storage)
        }
    }
}

struct AuthWrapperView: View {
    @EnvironmentObject var authVM: AuthViewModel
    var body: some View {
        Group {
            if authVM.isAuthenticated {
                DashboardView()
            } else {
                LoginView()
            }
        }
    }
}

struct LoginView: View {
    var body: some View {
        Text("Login Screen")
    }
}

struct DashboardView: View {
    var body: some View {
        Text("Dashboard")
    }
}