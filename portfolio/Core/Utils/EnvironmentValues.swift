import SwiftUI

private struct PortfolioRepositoryKey: EnvironmentKey {
    static let defaultValue: PortfolioRepository = PreviewPortfolioRepository()
}

extension EnvironmentValues {
    var portfolioRepository: PortfolioRepository {
        get { self[PortfolioRepositoryKey.self] }
        set { self[PortfolioRepositoryKey.self] = newValue }
    }
}
