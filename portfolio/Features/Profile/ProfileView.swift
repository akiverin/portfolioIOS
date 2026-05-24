import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var session: SessionViewModel
    @Environment(\.portfolioRepository) private var repository
    @FocusState private var focusedField: Field?
    @State private var authMode: AuthMode = .login

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    if let user = session.user {
                        signedIn(user)
                    } else {
                        authForm
                    }
                }
                .padding(18)
            }
            .background(AppBackground())
            .navigationTitle("Профиль")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func signedIn(_ user: AppUser) -> some View {
        VStack(spacing: 18) {
            profileCard(user)

            if user.isAdmin, let token = session.token {
                NavigationLink {
                    AdminView(repository: repository, token: token)
                } label: {
                    Label("Открыть административную панель", systemImage: "slider.horizontal.3")
                        .font(.system(.body, design: .rounded, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white)
                .background(PortfolioTheme.ink, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }

            Button(role: .destructive, action: session.signOut) {
                Label("Выйти из профиля", systemImage: "rectangle.portrait.and.arrow.right")
                    .font(.system(.body, design: .rounded, weight: .bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.plain)
            .foregroundStyle(PortfolioTheme.coral)
            .background(PortfolioTheme.coral.opacity(0.10), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    private func profileCard(_ user: AppUser) -> some View {
        SurfaceCard(padding: 0) {
            VStack(spacing: 0) {
                ZStack(alignment: .bottomLeading) {
                    HeroBackgroundPhoto()
                        .frame(height: 210)
                        .clipped()
                    PortfolioTheme.deepOverlay
                    HStack(alignment: .bottom, spacing: 14) {
                        avatar(user)
                        VStack(alignment: .leading, spacing: 6) {
                            Text(user.displayName)
                                .font(.system(.title2, design: .rounded, weight: .black))
                                .foregroundStyle(.white)
                                .lineLimit(2)
                            Text(user.email)
                                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.8))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                    }
                    .padding(16)
                }

                HStack(spacing: 10) {
                    statusChip(user.isAdmin ? "Администратор" : "Пользователь", user.isAdmin ? "checkmark.seal.fill" : "person.fill", user.isAdmin ? PortfolioTheme.mint : PortfolioTheme.accent)
                    statusChip("Firebase Auth", "lock.shield.fill", PortfolioTheme.gold)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
            }
        }
    }

    private func avatar(_ user: AppUser) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(.white.opacity(0.18))
            if let url = user.photoURL {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    ProgressView().tint(.white)
                }
            } else {
                ProfilePhoto()
            }
        }
        .frame(width: 82, height: 82)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(.white.opacity(0.8), lineWidth: 1)
        )
    }

    private func statusChip(_ title: String, _ icon: String, _ tint: Color) -> some View {
        Label(title, systemImage: icon)
            .font(.system(.caption, design: .rounded, weight: .black))
            .foregroundStyle(tint)
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .background(tint.opacity(0.12), in: Capsule())
    }

    private var authForm: some View {
        VStack(spacing: 18) {
            SurfaceCard(padding: 0) {
                ZStack(alignment: .bottomLeading) {
                    ProfilePhoto()
                        .frame(height: 260)
                        .clipped()
                    PortfolioTheme.deepOverlay
                    VStack(alignment: .leading, spacing: 10) {
                        Pill(title: "Account", systemImage: "person.crop.circle.fill", tint: .white)
                        Text("Профиль и админ-доступ")
                            .font(PortfolioTheme.title(34))
                            .foregroundStyle(.white)
                        Text("Войдите в аккаунт Firebase. Если роль пользователя admin, появится панель управления данными.")
                            .font(.system(.subheadline, design: .rounded, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.86))
                    }
                    .padding(18)
                }
            }

            SurfaceCard {
                VStack(alignment: .leading, spacing: 16) {
                    SectionHeader(eyebrow: "Firebase Auth", title: authMode.title)

                    Picker("Режим", selection: $authMode) {
                        ForEach(AuthMode.allCases) { mode in
                            Label(mode.segmentTitle, systemImage: mode.icon).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    if authMode == .register {
                        AppTextField(title: "Имя", systemImage: "person.fill", text: $session.displayName)
                            .focused($focusedField, equals: .name)
                    }
                    AppTextField(
                        title: "Email",
                        systemImage: "at",
                        text: $session.email,
                        keyboardType: .emailAddress
                    )
                    .focused($focusedField, equals: .email)
                    AppTextField(
                        title: "Пароль",
                        systemImage: "lock.fill",
                        text: $session.password,
                        isSecure: true
                    )
                    .focused($focusedField, equals: .password)

                    if case .failed(let message) = session.state {
                        Label(message, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(PortfolioTheme.coral)
                    }

                    PrimaryActionButton(
                        title: buttonTitle,
                        systemImage: authMode == .login ? "person.fill.checkmark" : "person.badge.plus",
                        isDisabled: isAuthDisabled,
                        action: {
                            focusedField = nil
                            switch authMode {
                            case .login:
                                session.signIn()
                            case .register:
                                session.signUp()
                            }
                        }
                    )
                }
            }
        }
    }

    private var buttonTitle: String {
        if session.state == .loading {
            return authMode == .login ? "Вхожу" : "Создаю"
        }
        return authMode == .login ? "Войти" : "Зарегистрироваться"
    }

    private var isAuthDisabled: Bool {
        session.email.isEmpty ||
        session.password.count < 6 ||
        session.state == .loading ||
        (authMode == .register && session.displayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }

    private enum AuthMode: String, CaseIterable, Identifiable {
        case login
        case register

        var id: String { rawValue }
        var segmentTitle: String { self == .login ? "Вход" : "Регистрация" }
        var title: String { self == .login ? "Вход в профиль" : "Создание профиля" }
        var icon: String { self == .login ? "person.fill.checkmark" : "person.badge.plus" }
    }

    private enum Field {
        case name
        case email
        case password
    }
}
