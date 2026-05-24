import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var theme: AppThemeController
    @State private var hapticsTrigger = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    header
                    themeSection
                    detailSection
                }
                .padding(18)
            }
            .background(AppBackground())
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.inline)
            .sensoryFeedback(.selection, trigger: hapticsTrigger)
        }
    }

    private var header: some View {
        SurfaceCard(padding: 0) {
            ZStack(alignment: .bottomLeading) {
                HeroBackgroundPhoto()
                    .frame(height: 220)
                    .clipped()
                PortfolioTheme.deepOverlay
                VStack(alignment: .leading, spacing: 10) {
                    Pill(title: "Personalization", systemImage: "paintpalette.fill", tint: .white)
                    Text("Тема под контекст")
                        .font(PortfolioTheme.title(34))
                        .foregroundStyle(.white)
                    Text("Цвета, стекло, поля и карточки адаптируются под выбранный режим.")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.86))
                }
                .padding(18)
            }
        }
    }

    private var themeSection: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader(eyebrow: "Внешний вид", title: "Цветовая схема")
                ForEach(AppThemeMode.allCases) { mode in
                    Button {
                        theme.mode = mode
                        hapticsTrigger += 1
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: mode.icon)
                                .font(.title3.bold())
                                .foregroundStyle(mode == theme.mode ? .white : PortfolioTheme.accent)
                                .frame(width: 36, height: 36)
                                .background(mode == theme.mode ? PortfolioTheme.accent : PortfolioTheme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(mode.title)
                                    .font(.system(.body, design: .rounded, weight: .bold))
                                    .foregroundStyle(PortfolioTheme.ink)
                                Text(description(for: mode))
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(PortfolioTheme.muted)
                            }
                            Spacer()
                            if mode == theme.mode {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(PortfolioTheme.mint)
                                    .symbolEffect(.bounce, value: hapticsTrigger)
                            }
                        }
                        .padding(12)
                        .background(mode == theme.mode ? PortfolioTheme.accent.opacity(0.10) : PortfolioTheme.input, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(mode == theme.mode ? PortfolioTheme.accent.opacity(0.35) : PortfolioTheme.line, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var detailSection: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("Новая версия", systemImage: "sparkles")
                    .font(.system(.title3, design: .rounded, weight: .black))
                    .foregroundStyle(PortfolioTheme.ink)
                Text("Добавлены адаптивные цвета, haptic feedback при выборе темы, skeleton-загрузки, glass-карточки и медиа-блоки для изображений и mp4.")
                    .font(PortfolioTheme.body())
                    .foregroundStyle(PortfolioTheme.muted)
            }
        }
    }

    private func description(for mode: AppThemeMode) -> String {
        switch mode {
        case .system:
            return "Повторяет настройки iOS"
        case .light:
            return "Теплый светлый интерфейс"
        case .dark:
            return "Контрастный темный режим"
        }
    }
}
