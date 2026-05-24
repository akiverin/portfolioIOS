import SwiftUI

struct PortfolioAppView: View {
    @StateObject private var session: SessionViewModel
    @StateObject private var theme = AppThemeController()

    init() {
        let config = FirebaseConfig.load()
        let firestore = FirestoreRESTClient(config: config)
        let auth = FirebaseAuthRESTClient(config: config)
        let authRepository = FirebaseAuthRepository(authClient: auth, firestoreClient: firestore)
        _session = StateObject(wrappedValue: SessionViewModel(repository: authRepository))
    }

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Главная", systemImage: "sparkles") }

            PortfolioCatalogView()
                .tabItem { Label("Проекты", systemImage: "folder") }

            AchievementsView()
                .tabItem { Label("Достижения", systemImage: "trophy") }

            GrantsView()
                .tabItem { Label("Гранты", systemImage: "wallet.pass") }

            ContactView()
                .tabItem { Label("Связь", systemImage: "paperplane") }

            ProfileView()
                .tabItem { Label("Профиль", systemImage: "person.crop.circle") }

            SettingsView()
                .tabItem { Label("Настройки", systemImage: "gearshape") }
        }
        .environmentObject(session)
        .environmentObject(theme)
        .environment(\.portfolioRepository, FirebasePortfolioRepository(client: FirestoreRESTClient(config: FirebaseConfig.load())))
        .preferredColorScheme(theme.mode.colorScheme)
        .tint(PortfolioTheme.accent)
    }
}
