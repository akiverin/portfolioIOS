import SwiftUI

struct ContactView: View {
    @Environment(\.portfolioRepository) private var repository
    @StateObject private var viewModel = ContactViewModel(repository: PreviewPortfolioRepository())
    @FocusState private var focusedField: Field?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    header
                    form
                }
                .padding(18)
            }
            .background(AppBackground())
            .navigationTitle("Связаться")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                viewModel.configure(repository: repository)
            }
            .alert("Сообщение отправлено", isPresented: $viewModel.sent) {
                Button("Готово", role: .cancel) {}
            } message: {
                Text("Спасибо! Я отвечу на письмо как можно быстрее.")
            }
            .sensoryFeedback(.success, trigger: viewModel.sent)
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
                    Pill(title: "Firestore messages", systemImage: "envelope.fill", tint: .white)
                    Text("Напишите мне")
                        .font(PortfolioTheme.title(34))
                        .foregroundStyle(.white)
                    Text("Форма сохраняет обращение в Firebase и выглядит как часть продукта, а не как системная таблица.")
                        .font(.system(.subheadline, design: .rounded, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.86))
                }
                .padding(18)
            }
        }
    }

    private var form: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(
                    eyebrow: "Контакт",
                    title: "Коротко о задаче",
                    subtitle: "Минимум полей, понятная валидация и отправка без визуального шума."
                )

                AppTextField(title: "Имя", systemImage: "person.fill", text: $viewModel.name)
                    .focused($focusedField, equals: .name)
                AppTextField(
                    title: "Email",
                    systemImage: "at",
                    text: $viewModel.email,
                    keyboardType: .emailAddress
                )
                .focused($focusedField, equals: .email)
                AppTextField(
                    title: "Сообщение",
                    systemImage: "text.alignleft",
                    text: $viewModel.message,
                    axis: .vertical,
                    lineLimit: 5...9
                )
                .focused($focusedField, equals: .message)

                validationHint

                PrimaryActionButton(
                    title: viewModel.state == .loading ? "Отправляю" : "Отправить сообщение",
                    systemImage: "paperplane.fill",
                    isDisabled: !viewModel.canSubmit || viewModel.state == .loading,
                    action: {
                        focusedField = nil
                        viewModel.submit()
                    }
                )
            }
        }
    }

    @ViewBuilder
    private var validationHint: some View {
        if case .failed(let message) = viewModel.state {
            Label(message, systemImage: "exclamationmark.triangle.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(PortfolioTheme.coral)
        } else if !viewModel.canSubmit {
            Label("Email должен содержать @, сообщение — не короче 10 символов.", systemImage: "info.circle.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(PortfolioTheme.muted)
        }
    }

    private enum Field {
        case name
        case email
        case message
    }
}
