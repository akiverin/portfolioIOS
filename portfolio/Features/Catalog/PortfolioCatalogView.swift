import SwiftUI

enum PortfolioDateSort: String, CaseIterable, Identifiable {
    case newest
    case oldest

    var id: String { rawValue }
    var title: String { self == .newest ? "Сначала новые" : "Сначала старые" }
    var icon: String { self == .newest ? "arrow.down" : "arrow.up" }
}

struct PortfolioCatalogView: View {
    @Environment(\.portfolioRepository) private var repository
    @StateObject private var viewModel = PortfolioCatalogViewModel(repository: PreviewPortfolioRepository())
    @State private var sort: PortfolioDateSort = .newest

    private var projects: [Project] {
        viewModel.filteredProjects.sortedByDate(sort)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                AsyncStateView(state: viewModel.state, retry: viewModel.load) {
                    VStack(spacing: 18) {
                        SectionHeader(
                            eyebrow: "Проекты",
                            title: "Работы с обложками и видео",
                            subtitle: "Проекты подтягиваются из Firestore. Карточки показывают изображения и mp4-обложки без выхода за границы."
                        )
                        controls
                        LazyVStack(spacing: 16) {
                            ForEach(projects) { project in
                                NavigationLink {
                                    DetailView(
                                        title: project.title,
                                        subtitle: project.date?.formatted(date: .abbreviated, time: .omitted),
                                        text: project.desc,
                                        imageURL: project.coverURL,
                                        isVideo: project.isVideoCover,
                                        tint: PortfolioTheme.accent,
                                        link: project.link ?? project.github ?? project.behance
                                    )
                                } label: {
                                    PortfolioItemCard(
                                        title: project.title,
                                        desc: project.desc,
                                        date: project.date,
                                        imageURL: project.coverURL,
                                        isVideo: project.isVideoCover,
                                        tint: PortfolioTheme.accent,
                                        icon: project.isVideoCover ? "play.rectangle.fill" : "folder.fill"
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(18)
            }
            .background(AppBackground())
            .navigationTitle("Проекты")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $viewModel.searchText, prompt: "Название или описание")
            .onAppear {
                viewModel.configure(repository: repository)
                if viewModel.state == .idle {
                    viewModel.load()
                }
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

struct PortfolioItemCard: View {
    let title: String
    let desc: String
    let date: Date?
    let imageURL: URL?
    let isVideo: Bool
    let tint: Color
    let icon: String

    var body: some View {
        SurfaceCard(padding: 0) {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .bottomLeading) {
                    RemotePortfolioMedia(url: imageURL, isVideo: isVideo, tint: tint, icon: icon)
                        .frame(maxWidth: .infinity)
                        .frame(height: 178)
                        .clipped()
                    HStack {
                        if let date {
                            Text(date.formatted(date: .abbreviated, time: .omitted))
                                .font(.system(.caption, design: .rounded, weight: .black))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(.black.opacity(0.38), in: Capsule())
                        }
                        Spacer()
                        Image(systemName: isVideo ? "play.fill" : "arrow.up.right")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(9)
                            .background(.black.opacity(0.38), in: Circle())
                    }
                    .padding(12)
                }

                VStack(alignment: .leading, spacing: 9) {
                    Text(title)
                        .font(.system(.title3, design: .rounded, weight: .black))
                        .foregroundStyle(PortfolioTheme.ink)
                        .lineLimit(2)
                    Text(desc)
                        .font(PortfolioTheme.body())
                        .foregroundStyle(PortfolioTheme.muted)
                        .lineLimit(3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct GrantCard: View {
    let grant: Grant

    var body: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 12) {
                    icon
                    VStack(alignment: .leading, spacing: 7) {
                        Text(grant.title)
                            .font(.system(.headline, design: .rounded, weight: .black))
                            .foregroundStyle(PortfolioTheme.ink)
                        Text(grant.desc)
                            .font(PortfolioTheme.body())
                            .foregroundStyle(PortfolioTheme.muted)
                            .lineLimit(4)
                    }
                    Spacer(minLength: 8)
                }
                HStack {
                    Label(period, systemImage: "calendar")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(PortfolioTheme.accent)
                    Spacer()
                    Text("\(grant.sum) ₽")
                        .font(.system(.headline, design: .rounded, weight: .black).monospacedDigit())
                        .contentTransition(.numericText())
                        .foregroundStyle(PortfolioTheme.mint)
                }
            }
        }
    }

    private var icon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(PortfolioTheme.mint.opacity(0.12))
                .frame(width: 52, height: 52)
            Image(systemName: symbol)
                .font(.title3.bold())
                .foregroundStyle(PortfolioTheme.mint)
        }
    }

    private var symbol: String {
        switch grant.icon {
        case "govScience": return "building.columns.fill"
        case "polytech": return "graduationcap.fill"
        case "moscow": return "star.circle.fill"
        default: return "wallet.pass.fill"
        }
    }

    private var period: String {
        guard let start = grant.startDate, let end = grant.endDate else { return "Период уточняется" }
        return "\(start.formatted(date: .abbreviated, time: .omitted)) - \(end.formatted(date: .abbreviated, time: .omitted))"
    }
}

struct DetailView: View {
    let title: String
    let subtitle: String?
    let text: String
    let imageURL: URL?
    let isVideo: Bool
    let tint: Color
    let link: URL?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                RemotePortfolioMedia(url: imageURL, isVideo: isVideo, tint: tint, icon: isVideo ? "play.rectangle.fill" : "photo.fill")
                    .frame(maxWidth: .infinity)
                    .frame(height: 320)
                    .clipped()
                SectionHeader(eyebrow: subtitle ?? "Подробнее", title: title)
                Text(text)
                    .font(PortfolioTheme.body())
                    .foregroundStyle(PortfolioTheme.graphite)
                    .fixedSize(horizontal: false, vertical: true)
                if let link {
                    Link(destination: link) {
                        Label("Открыть ссылку", systemImage: "safari.fill")
                            .font(.system(.body, design: .rounded, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                    .background(tint, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
            .padding(18)
        }
        .background(AppBackground())
        .navigationBarTitleDisplayMode(.inline)
    }
}

extension Array where Element: PortfolioItem {
    func sortedByDate(_ sort: PortfolioDateSort) -> [Element] {
        sorted { lhs, rhs in
            let left = lhs.date ?? .distantPast
            let right = rhs.date ?? .distantPast
            return sort == .newest ? left > right : left < right
        }
    }
}
