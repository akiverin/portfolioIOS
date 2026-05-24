import SwiftUI

struct HomeView: View {
    @Environment(\.portfolioRepository) private var repository
    @StateObject private var viewModel = PortfolioCatalogViewModel(repository: PreviewPortfolioRepository())

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    hero
                    stats
                    about
                    work
                    featuredProjects
                    compactPreview(
                        title: "Достижения",
                        systemImage: "trophy.fill",
                        tint: PortfolioTheme.coral,
                        items: viewModel.achievements.map(\.title)
                    )
                    compactPreview(
                        title: "Гранты",
                        systemImage: "star.circle.fill",
                        tint: PortfolioTheme.mint,
                        items: viewModel.grants.map(\.title)
                    )
                }
                .padding(18)
            }
            .background(AppBackground())
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.configure(repository: repository)
                if viewModel.state == .idle {
                    viewModel.load()
                }
            }
        }
    }

    private var hero: some View {
        SurfaceCard(padding: 0) {
            ZStack(alignment: .bottomLeading) {
                HeroBackgroundPhoto()
                    .frame(height: 520)
                    .clipped()

                PortfolioTheme.deepOverlay

                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .bottom, spacing: 14) {
                        ProfilePhoto()
                            .frame(width: 96, height: 96)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .stroke(.white.opacity(0.78), lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.22), radius: 18, x: 0, y: 10)

                        VStack(alignment: .leading, spacing: 8) {
                            Pill(title: "Портфолио", systemImage: "sparkles", tint: .white)
                            Text("Frontend разработчик")
                                .font(PortfolioTheme.title(36))
                                .foregroundStyle(.white)
                                .minimumScaleFactor(0.64)
                        }
                    }

                    Text("Разработчик интерфейсов, исследователь и начинающий дизайнер.")
                        .font(.system(.title3, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.86))
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 8) {
                        Pill(title: "SwiftUI", systemImage: "swift", tint: .white)
                        Pill(title: "Firebase", systemImage: "cloud.fill", tint: .white)
                        Pill(title: "Admin", systemImage: "slider.horizontal.3", tint: .white)
                    }
                    .labelStyle(.titleAndIcon)
                }
                .padding(22)
            }
        }
    }

    private var stats: some View {
        HStack(spacing: 10) {
            metric("6+", "лет в интерфейсах", PortfolioTheme.accent)
            metric("2025", "диплом с отличием", PortfolioTheme.coral)
            metric("2027", "магистратура", PortfolioTheme.mint)
        }
    }

    private func metric(_ value: String, _ label: String, _ tint: Color) -> some View {
        SurfaceCard(padding: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(value)
                    .font(.system(.title2, design: .rounded, weight: .black))
                    .foregroundStyle(tint)
                    .minimumScaleFactor(0.7)
                Text(label)
                    .font(.system(.caption, design: .rounded, weight: .semibold))
                    .foregroundStyle(PortfolioTheme.muted)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)
            }
            .frame(maxWidth: .infinity, minHeight: 70, alignment: .leading)
        }
    }

    private var about: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader(
                    eyebrow: "Обо мне",
                    title: "Дизайн, код и исследовательская дисциплина",
                    subtitle: "Приложение переносит сайт-портфолио в нативный мобильный формат: публичный каталог, авторизация, обратная связь и управление данными."
                )
                HStack(spacing: 10) {
                    Pill(title: "UI/UX", systemImage: "rectangle.3.group", tint: PortfolioTheme.accent)
                    Pill(title: "Наука", systemImage: "graduationcap.fill", tint: PortfolioTheme.gold)
                    Pill(title: "Продукты", systemImage: "briefcase.fill", tint: PortfolioTheme.mint)
                }
            }
        }
    }

    private var work: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader(
                    eyebrow: "Работа",
                    title: "ООО «Студия КТС»",
                    subtitle: "Младший фронтенд-разработчик. Работаю над корпоративными проектами."
                )
                HStack(spacing: 10) {
                    Pill(title: "Frontend", systemImage: "curlybraces", tint: PortfolioTheme.accent)
                    Pill(title: "Design systems", systemImage: "square.stack.3d.up.fill", tint: PortfolioTheme.mint)
                }
            }
        }
    }

    private var featuredProjects: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Проекты", "folder.fill", PortfolioTheme.accent)
            if isLoading {
                SkeletonCard()
            } else if let errorMessage {
                errorHint(errorMessage)
            } else {
                ForEach(viewModel.projects.prefix(2)) { project in
                    ProjectFeatureCard(project: project)
                }
                if viewModel.projects.isEmpty {
                    emptyHint("Проекты появятся после загрузки.")
                }
            }
        }
    }

    private func compactPreview(title: String, systemImage: String, tint: Color, items: [String]) -> some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 12) {
                sectionTitle(title, systemImage, tint)
                if isLoading {
                    VStack(spacing: 8) {
                        SkeletonBlock(height: 18, cornerRadius: 6)
                        SkeletonBlock(height: 18, cornerRadius: 6)
                    }
                } else if let errorMessage {
                    errorHint(errorMessage)
                } else if items.isEmpty {
                    emptyHint("Данные подтянутся из Firestore.")
                } else {
                    ForEach(Array(items.prefix(3).enumerated()), id: \.offset) { _, item in
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(tint)
                            Text(item)
                                .font(PortfolioTheme.body(.semibold))
                                .foregroundStyle(PortfolioTheme.ink)
                                .lineLimit(2)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var isLoading: Bool {
        viewModel.state == .idle || viewModel.state == .loading
    }

    private var errorMessage: String? {
        if case .failed(let message) = viewModel.state {
            return message
        }
        return nil
    }

    private func sectionTitle(_ title: String, _ systemImage: String, _ tint: Color) -> some View {
        Label(title, systemImage: systemImage)
            .font(.system(.title2, design: .rounded, weight: .black))
            .foregroundStyle(PortfolioTheme.ink)
            .symbolRenderingMode(.hierarchical)
            .tint(tint)
    }

    private func emptyHint(_ text: String) -> some View {
        Text(text)
            .font(PortfolioTheme.body(.medium))
            .foregroundStyle(PortfolioTheme.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func errorHint(_ text: String) -> some View {
        Label(text, systemImage: "wifi.exclamationmark")
            .font(PortfolioTheme.body(.semibold))
            .foregroundStyle(PortfolioTheme.coral)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct ProjectFeatureCard: View {
    let project: Project

    var body: some View {
        SurfaceCard(padding: 0) {
            VStack(alignment: .leading, spacing: 0) {
                RemotePortfolioMedia(url: project.coverURL, isVideo: project.isVideoCover, tint: PortfolioTheme.accent, icon: project.isVideoCover ? "play.rectangle.fill" : "folder.fill")
                    .frame(maxWidth: .infinity)
                    .frame(height: 190)
                    .clipped()
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(project.title)
                            .font(.system(.title3, design: .rounded, weight: .black))
                            .foregroundStyle(PortfolioTheme.ink)
                        Spacer()
                        if let date = project.date {
                            Text(date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption.weight(.bold))
                                .foregroundStyle(PortfolioTheme.accent)
                        }
                    }
                    Text(project.desc)
                        .font(PortfolioTheme.body())
                        .foregroundStyle(PortfolioTheme.muted)
                        .lineLimit(3)
                }
                .padding(16)
            }
        }
    }
}
