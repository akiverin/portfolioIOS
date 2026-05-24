import AVKit
import Combine
import SwiftUI
import UIKit

extension Color {
    init(light: UIColor, dark: UIColor) {
        self.init(UIColor { traits in
            traits.userInterfaceStyle == .dark ? dark : light
        })
    }
}

enum PortfolioTheme {
    static var ink: Color { Color(light: UIColor(red: 0.07, green: 0.07, blue: 0.09, alpha: 1), dark: UIColor(red: 0.94, green: 0.95, blue: 0.98, alpha: 1)) }
    static var graphite: Color { Color(light: UIColor(red: 0.22, green: 0.23, blue: 0.28, alpha: 1), dark: UIColor(red: 0.76, green: 0.78, blue: 0.84, alpha: 1)) }
    static var muted: Color { Color(light: UIColor(red: 0.48, green: 0.50, blue: 0.57, alpha: 1), dark: UIColor(red: 0.62, green: 0.65, blue: 0.72, alpha: 1)) }
    static var accent: Color { Color(light: UIColor(red: 0.03, green: 0.34, blue: 0.92, alpha: 1), dark: UIColor(red: 0.44, green: 0.72, blue: 1.00, alpha: 1)) }
    static var mint: Color { Color(light: UIColor(red: 0.00, green: 0.58, blue: 0.50, alpha: 1), dark: UIColor(red: 0.26, green: 0.86, blue: 0.74, alpha: 1)) }
    static var coral: Color { Color(light: UIColor(red: 0.90, green: 0.26, blue: 0.23, alpha: 1), dark: UIColor(red: 1.00, green: 0.45, blue: 0.42, alpha: 1)) }
    static var gold: Color { Color(light: UIColor(red: 0.90, green: 0.58, blue: 0.12, alpha: 1), dark: UIColor(red: 1.00, green: 0.78, blue: 0.30, alpha: 1)) }
    static var paper: Color { Color(light: UIColor(red: 0.97, green: 0.96, blue: 0.93, alpha: 1), dark: UIColor(red: 0.04, green: 0.045, blue: 0.06, alpha: 1)) }
    static var surface: Color { Color(light: UIColor(red: 1.00, green: 0.99, blue: 0.97, alpha: 0.78), dark: UIColor(red: 0.11, green: 0.12, blue: 0.16, alpha: 0.72)) }
    static var input: Color { Color(light: UIColor(red: 1.00, green: 1.00, blue: 0.99, alpha: 0.88), dark: UIColor(red: 0.12, green: 0.13, blue: 0.17, alpha: 0.82)) }
    static var line: Color { Color(light: UIColor.black.withAlphaComponent(0.08), dark: UIColor.white.withAlphaComponent(0.12)) }
    static var placeholder: Color { Color(light: UIColor.black.withAlphaComponent(0.10), dark: UIColor.white.withAlphaComponent(0.09)) }

    static var heroGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(light: UIColor(red: 0.97, green: 0.92, blue: 0.84, alpha: 1), dark: UIColor(red: 0.11, green: 0.13, blue: 0.19, alpha: 1)),
                Color(light: UIColor(red: 0.88, green: 0.95, blue: 0.98, alpha: 1), dark: UIColor(red: 0.05, green: 0.24, blue: 0.33, alpha: 1)),
                Color(light: UIColor(red: 0.94, green: 0.97, blue: 0.92, alpha: 1), dark: UIColor(red: 0.20, green: 0.10, blue: 0.12, alpha: 1))
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var deepOverlay: LinearGradient {
        LinearGradient(
            colors: [.black.opacity(0.72), .black.opacity(0.38), .black.opacity(0.05)],
            startPoint: .bottomLeading,
            endPoint: .topTrailing
        )
    }

    static func title(_ size: CGFloat = 34) -> Font {
        .system(size: size, weight: .black, design: .rounded)
    }

    static func body(_ weight: Font.Weight = .regular) -> Font {
        .system(.body, design: .rounded, weight: weight)
    }
}

enum AppThemeMode: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "Системная"
        case .light: return "Светлая"
        case .dark: return "Темная"
        }
    }

    var icon: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.stars.fill"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

@MainActor
final class AppThemeController: ObservableObject {
    @Published var mode: AppThemeMode {
        didSet { UserDefaults.standard.set(mode.rawValue, forKey: storageKey) }
    }

    private let storageKey = "portfolio.theme.mode"

    init() {
        let raw = UserDefaults.standard.string(forKey: storageKey) ?? AppThemeMode.system.rawValue
        mode = AppThemeMode(rawValue: raw) ?? .system
    }
}

struct AppBackground: View {
    var body: some View {
        ZStack {
            PortfolioTheme.paper
            PortfolioTheme.heroGradient
                .opacity(0.42)
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(0.72)
        }
        .ignoresSafeArea()
    }
}

struct SurfaceCard<Content: View>: View {
    let content: Content
    var padding: CGFloat = 18

    init(padding: CGFloat = 18, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .background(PortfolioTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(PortfolioTheme.line, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.08), radius: 18, x: 0, y: 10)
    }
}

typealias GlassPanel = SurfaceCard

struct SectionHeader: View {
    let eyebrow: String
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(eyebrow.uppercased())
                .font(.system(.caption, design: .rounded, weight: .black))
                .tracking(0.8)
                .foregroundStyle(PortfolioTheme.accent)
            Text(title)
                .font(PortfolioTheme.title())
                .foregroundStyle(PortfolioTheme.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle {
                Text(subtitle)
                    .font(PortfolioTheme.body())
                    .foregroundStyle(PortfolioTheme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct Pill: View {
    let title: String
    let systemImage: String
    var tint: Color = PortfolioTheme.accent

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.system(.caption, design: .rounded, weight: .bold))
            .foregroundStyle(tint)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(.thinMaterial, in: Capsule())
            .overlay(Capsule().stroke(tint.opacity(0.25), lineWidth: 1))
    }
}

struct RemoteCoverImage: View {
    let url: URL?
    var tint: Color = PortfolioTheme.accent
    var icon: String = "photo"

    var body: some View {
        RemotePortfolioMedia(url: url, isVideo: false, tint: tint, icon: icon)
    }
}

struct RemotePortfolioMedia: View {
    let url: URL?
    var isVideo: Bool
    var tint: Color = PortfolioTheme.accent
    var icon: String = "photo"

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(PortfolioTheme.heroGradient)
                if let url {
                    if isVideo {
                        RemoteVideoPreview(url: url)
                    } else {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .empty:
                                SkeletonBlock(cornerRadius: 14)
                            case .success(let image):
                                image
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: proxy.size.width, height: proxy.size.height)
                            case .failure:
                                placeholder
                            @unknown default:
                                placeholder
                            }
                        }
                    }
                } else {
                    placeholder
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(alignment: .bottomLeading) {
                LinearGradient(colors: [.black.opacity(0.34), .clear], startPoint: .bottom, endPoint: .top)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(.white.opacity(0.38), lineWidth: 1)
            )
        }
        .clipped()
    }

    private var placeholder: some View {
        ZStack {
            Rectangle()
                .fill(tint.gradient)
            Image(systemName: icon)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(.white.opacity(0.9))
        }
    }
}

private struct RemoteVideoPreview: View {
    let url: URL
    @State private var player: AVPlayer?

    var body: some View {
        VideoPlayer(player: player)
            .disabled(true)
            .onAppear {
                guard player == nil else { return }
                let nextPlayer = AVPlayer(url: url)
                nextPlayer.isMuted = true
                player = nextPlayer
            }
            .onDisappear {
                player?.pause()
            }
    }
}

struct BundlePhoto: View {
    let name: String
    let fallbackIcon: String

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                if
                    let url = Bundle.main.url(forResource: name, withExtension: "png")
                        ?? Bundle.main.url(forResource: name, withExtension: "png", subdirectory: "Resources")
                        ?? Bundle.main.url(forResource: name, withExtension: "jpg", subdirectory: "Resources")
                        ?? Bundle.main.url(forResource: name, withExtension: "jpg"),
                    let image = UIImage(contentsOfFile: url.path)
                {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                } else {
                    ZStack {
                        PortfolioTheme.heroGradient
                        Image(systemName: fallbackIcon)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: proxy.size.width, height: proxy.size.height)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .clipped()
    }
}

struct HeroBackgroundPhoto: View {
    var body: some View {
        BundlePhoto(name: "hero-generated", fallbackIcon: "sparkles")
    }
}

struct ProfilePhoto: View {
    var body: some View {
        BundlePhoto(name: "profile-photo", fallbackIcon: "person.fill")
    }
}

struct AppTextField: View {
    let title: String
    let systemImage: String
    @Binding var text: String
    var axis: Axis = .horizontal
    var keyboardType: UIKeyboardType = .default
    var isSecure = false
    var lineLimit: ClosedRange<Int> = 1...1

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: systemImage)
                .font(.system(.caption, design: .rounded, weight: .bold))
                .foregroundStyle(PortfolioTheme.graphite)

            HStack(alignment: axis == .vertical ? .top : .center, spacing: 10) {
                Image(systemName: systemImage)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(PortfolioTheme.accent)
                    .frame(width: 20)
                    .padding(.top, axis == .vertical ? 4 : 0)

                if isSecure {
                    SecureField(title, text: $text)
                        .textInputAutocapitalization(.never)
                } else {
                    TextField(title, text: $text, axis: axis)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(keyboardType == .emailAddress ? .never : .sentences)
                        .lineLimit(lineLimit)
                }
            }
            .font(PortfolioTheme.body(.medium))
            .foregroundStyle(PortfolioTheme.ink)
            .tint(PortfolioTheme.accent)
            .padding(14)
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .background(PortfolioTheme.input, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(PortfolioTheme.line, lineWidth: 1)
            )
        }
    }
}

struct PrimaryActionButton: View {
    let title: String
    let systemImage: String
    var isDisabled = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(.body, design: .rounded, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
        .background(isDisabled ? PortfolioTheme.muted : PortfolioTheme.accent, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .opacity(isDisabled ? 0.65 : 1)
        .disabled(isDisabled)
    }
}

struct SkeletonBlock: View {
    var height: CGFloat? = nil
    var cornerRadius: CGFloat = 12
    @State private var phase = false

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [PortfolioTheme.placeholder, PortfolioTheme.placeholder.opacity(0.35), PortfolioTheme.placeholder],
                    startPoint: phase ? .topLeading : .bottomTrailing,
                    endPoint: phase ? .bottomTrailing : .topLeading
                )
            )
            .frame(height: height)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
                    phase = true
                }
            }
    }
}

struct SkeletonCard: View {
    var body: some View {
        SurfaceCard(padding: 0) {
            VStack(alignment: .leading, spacing: 0) {
                SkeletonBlock(height: 170, cornerRadius: 14)
                VStack(alignment: .leading, spacing: 10) {
                    SkeletonBlock(height: 18, cornerRadius: 6)
                    SkeletonBlock(height: 14, cornerRadius: 6)
                    SkeletonBlock(height: 14, cornerRadius: 6)
                        .frame(width: 180)
                }
                .padding(16)
            }
        }
    }
}

struct AsyncStateView<Content: View>: View {
    let state: LoadingState
    let retry: () -> Void
    let content: Content

    init(state: LoadingState, retry: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.state = state
        self.retry = retry
        self.content = content()
    }

    var body: some View {
        switch state {
        case .idle, .loading:
            VStack(spacing: 14) {
                SkeletonCard()
                SkeletonCard()
            }
        case .empty:
            ContentUnavailableView("Пока пусто", systemImage: "tray", description: Text("Данные появятся после публикации в Firestore."))
        case .failed(let message):
            ContentUnavailableView {
                Label("Не удалось загрузить", systemImage: "wifi.exclamationmark")
            } description: {
                Text(message)
            } actions: {
                Button("Повторить", action: retry)
                    .buttonStyle(.borderedProminent)
            }
        case .loaded:
            content
        }
    }
}
