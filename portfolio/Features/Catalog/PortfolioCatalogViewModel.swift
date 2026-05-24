import Foundation
import Combine

@MainActor
final class PortfolioCatalogViewModel: ObservableObject {
    @Published var projects: [Project] = []
    @Published var achievements: [Achievement] = []
    @Published var grants: [Grant] = []
    @Published var state: LoadingState = .idle
    @Published var searchText = ""

    private var repository: PortfolioRepository

    init(repository: PortfolioRepository) {
        self.repository = repository
    }

    func configure(repository: PortfolioRepository) {
        self.repository = repository
    }

    var filteredProjects: [Project] { filter(projects) }
    var filteredAchievements: [Achievement] {
        guard !searchText.isEmpty else { return achievements }
        return achievements.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.desc.localizedCaseInsensitiveContains(searchText) ||
            $0.badges.contains { $0.title.localizedCaseInsensitiveContains(searchText) }
        }
    }
    var filteredGrants: [Grant] {
        guard !searchText.isEmpty else { return grants }
        return grants.filter { $0.title.localizedCaseInsensitiveContains(searchText) || $0.desc.localizedCaseInsensitiveContains(searchText) }
    }

    func load() {
        state = .loading
        Task {
            do {
                async let projects = repository.fetchProjects()
                async let achievements = repository.fetchAchievements()
                async let grants = repository.fetchGrants()
                self.projects = try await projects
                self.achievements = try await achievements
                self.grants = try await grants
                state = self.projects.isEmpty && self.achievements.isEmpty && self.grants.isEmpty ? .empty : .loaded
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }

    private func filter<T: PortfolioItem>(_ items: [T]) -> [T] {
        guard !searchText.isEmpty else { return items }
        return items.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.desc.localizedCaseInsensitiveContains(searchText)
        }
    }
}
