import SwiftUI

struct AchievementsView: View {
    @Environment(\.portfolioRepository) private var repository
    @StateObject private var viewModel = PortfolioCatalogViewModel(repository: PreviewPortfolioRepository())
    @State private var sort: PortfolioDateSort = .newest

    private var achievements: [Achievement] {
        viewModel.filteredAchievements.sortedByDate(sort)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                AsyncStateView(state: viewModel.state, retry: viewModel.load) {
                    VStack(spacing: 18) {
                        hero
                        controls
                        LazyVStack(spacing: 16) {
                            ForEach(achievements) { achievement in
                                NavigationLink {
                                    DetailView(
                                        title: achievement.title,
                                        subtitle: achievement.date?.formatted(date: .abbreviated, time: .omitted),
                                        text: achievement.desc,
                                        imageURL: achievement.coverURL,
                                        isVideo: achievement.isVideoCover,
                                        tint: PortfolioTheme.coral,
                                        link: achievement.link
                                    )
                                } label: {
                                    AchievementCard(achievement: achievement)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(18)
            }
            .background(AppBackground())
            .navigationTitle("Достижения")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $viewModel.searchText, prompt: "Название, описание, бейдж")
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
                    .frame(height: 250)
                    .clipped()
                PortfolioTheme.deepOverlay
                VStack(alignment: .leading, spacing: 10) {
                    Pill(title: "\(achievements.count) записей", systemImage: "trophy.fill", tint: .white)
                    Text("Достижения")
                        .font(PortfolioTheme.title(38))
                        .foregroundStyle(.white)
                    Text("Награды, публикации, конференции и важные академические результаты с датами и обложками.")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.86))
                }
                .padding(18)
            }
        }
    }

    private var controls: some View {
        SurfaceCard(padding: 12) {
            Picker("Сортировка", selection: $sort) {
                ForEach(PortfolioDateSort.allCases) { option in
                    Label(option.title, systemImage: option.icon).tag(option)
                }
            }
            .pickerStyle(.segmented)
        }
    }
}

private struct AchievementCard: View {
    let achievement: Achievement

    var body: some View {
        SurfaceCard(padding: 0) {
            VStack(alignment: .leading, spacing: 0) {
                RemotePortfolioMedia(
                    url: achievement.coverURL,
                    isVideo: achievement.isVideoCover,
                    tint: PortfolioTheme.coral,
                    icon: "trophy.fill"
                )
                .frame(maxWidth: .infinity)
                .frame(height: 190)
                .clipped()

                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(achievement.title)
                                .font(.system(.title3, design: .rounded, weight: .black))
                                .foregroundStyle(PortfolioTheme.ink)
                                .lineLimit(2)
                            if let date = achievement.date {
                                Label(date.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(PortfolioTheme.coral)
                            }
                        }
                        Spacer()
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.title3)
                            .foregroundStyle(PortfolioTheme.coral)
                    }
                    Text(achievement.desc)
                        .font(PortfolioTheme.body())
                        .foregroundStyle(PortfolioTheme.muted)
                        .lineLimit(3)
                    if !achievement.badges.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(achievement.badges) { badge in
                                    Pill(title: badge.title, systemImage: "seal.fill", tint: PortfolioTheme.gold)
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
        }
    }
}
