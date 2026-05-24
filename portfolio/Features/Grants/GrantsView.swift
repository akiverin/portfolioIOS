import SwiftUI

private enum GrantSort: String, CaseIterable, Identifiable {
    case newest
    case oldest
    case amount

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newest: return "Новые"
        case .oldest: return "Старые"
        case .amount: return "По сумме"
        }
    }
}

struct GrantsView: View {
    @Environment(\.portfolioRepository) private var repository
    @StateObject private var viewModel = PortfolioCatalogViewModel(repository: PreviewPortfolioRepository())
    @State private var sort: GrantSort = .newest

    private var grants: [Grant] {
        let filtered = viewModel.filteredGrants
        switch sort {
        case .newest:
            return filtered.sorted { ($0.startDate ?? .distantPast) > ($1.startDate ?? .distantPast) }
        case .oldest:
            return filtered.sorted { ($0.startDate ?? .distantPast) < ($1.startDate ?? .distantPast) }
        case .amount:
            return filtered.sorted { $0.sum > $1.sum }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                AsyncStateView(state: viewModel.state, retry: viewModel.load) {
                    VStack(spacing: 18) {
                        hero
                        controls
                        summary
                        LazyVStack(spacing: 14) {
                            ForEach(grants) { grant in
                                GrantCard(grant: grant)
                            }
                        }
                    }
                }
                .padding(18)
            }
            .background(AppBackground())
            .navigationTitle("Гранты")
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

    private var hero: some View {
        SurfaceCard(padding: 0) {
            ZStack(alignment: .bottomLeading) {
                HeroBackgroundPhoto()
                    .frame(height: 230)
                    .clipped()
                PortfolioTheme.deepOverlay
                VStack(alignment: .leading, spacing: 10) {
                    Pill(title: "Поддержка проектов", systemImage: "wallet.pass.fill", tint: .white)
                    Text("Гранты и стипендии")
                        .font(PortfolioTheme.title(36))
                        .foregroundStyle(.white)
                    Text("Отдельный экран для финансовой и академической поддержки с периодами и суммами.")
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
                ForEach(GrantSort.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var summary: some View {
        HStack(spacing: 10) {
            metric("\(grants.count)", "записей", PortfolioTheme.accent)
            metric("\(grants.reduce(0) { $0 + $1.sum }) ₽", "общая сумма", PortfolioTheme.mint)
        }
    }

    private func metric(_ value: String, _ label: String, _ tint: Color) -> some View {
        SurfaceCard(padding: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(.title3, design: .rounded, weight: .black).monospacedDigit())
                    .foregroundStyle(tint)
                    .minimumScaleFactor(0.65)
                    .lineLimit(1)
                Text(label)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(PortfolioTheme.muted)
            }
        }
    }
}
