import SwiftUI
import UIKit

struct AdminView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: AdminViewModel

    init(repository: PortfolioRepository, token: String) {
        _viewModel = StateObject(wrappedValue: AdminViewModel(repository: repository, token: token))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                header
                sectionPicker
                draftForm
                documents
            }
            .padding(18)
        }
        .background(AppBackground())
        .navigationTitle("Админ-панель")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(PortfolioTheme.ink)
                        .frame(width: 36, height: 36)
                        .background(.thinMaterial, in: Circle())
                        .overlay(Circle().stroke(PortfolioTheme.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Назад")
            }
        }
        .sheet(item: $viewModel.editingDocument) { document in
            AdminEditSheet(
                section: viewModel.selected,
                document: document,
                draft: $viewModel.editDraft,
                save: viewModel.updateEditingDocument,
                cancel: viewModel.cancelEditing
            )
        }
        .task {
            if viewModel.state == .idle {
                viewModel.load()
            }
        }
    }

    private var header: some View {
        SectionHeader(
            eyebrow: "Firestore Admin",
            title: "Управление контентом",
            subtitle: "Быстрое редактирование коллекций портфолио прямо из мобильного приложения."
        )
    }

    private var sectionPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(AdminSection.all) { section in
                    Button {
                        viewModel.select(section)
                    } label: {
                        Label(section.title, systemImage: section.icon)
                            .font(.system(.caption, design: .rounded, weight: .black))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .foregroundStyle(viewModel.selected == section ? .white : PortfolioTheme.ink)
                            .background(
                                viewModel.selected == section ? PortfolioTheme.ink : PortfolioTheme.surface,
                                in: Capsule()
                            )
                            .overlay(
                                Capsule()
                                    .stroke(PortfolioTheme.line, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private var draftForm: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader(
                    eyebrow: viewModel.selected.title,
                    title: "Создание документа",
                    subtitle: "Заполните только нужные поля. Даты будут сохранены как timestamp текущего момента."
                )

                AdminFieldsForm(fields: viewModel.selected.fields, values: $viewModel.draft)

                PrimaryActionButton(
                    title: "Создать запись",
                    systemImage: "plus.circle.fill",
                    isDisabled: viewModel.draft.values.allSatisfy(\.isEmpty) || viewModel.state == .loading,
                    action: viewModel.saveDraft
                )
            }
        }
    }

    private var documents: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Документы", systemImage: "tablecells.fill")
                .font(.system(.title3, design: .rounded, weight: .black))
                .foregroundStyle(PortfolioTheme.ink)

            switch viewModel.state {
            case .loading, .idle:
                SurfaceCard {
                    HStack {
                        ProgressView().tint(PortfolioTheme.accent)
                        Text("Загружаю коллекцию")
                            .font(PortfolioTheme.body(.medium))
                            .foregroundStyle(PortfolioTheme.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            case .failed(let message):
                SurfaceCard {
                    Label(message, systemImage: "exclamationmark.triangle.fill")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(PortfolioTheme.coral)
                }
            case .empty:
                SurfaceCard {
                    Text("В коллекции пока нет документов.")
                        .font(PortfolioTheme.body(.medium))
                        .foregroundStyle(PortfolioTheme.muted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            case .loaded:
                ForEach(viewModel.documents) { document in
                    AdminDocumentCard(
                        document: document,
                        fields: viewModel.selected.fields,
                        edit: { viewModel.beginEditing(document) },
                        delete: { viewModel.delete(document) }
                    )
                }
            }
        }
    }
}

private struct AdminDocumentCard: View {
    let document: AdminDocument
    let fields: [String]
    let edit: () -> Void
    let delete: () -> Void

    var body: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.system(.headline, design: .rounded, weight: .black))
                            .foregroundStyle(PortfolioTheme.ink)
                            .lineLimit(2)
                        Text(document.id)
                            .font(.caption.monospaced())
                            .foregroundStyle(PortfolioTheme.muted)
                            .lineLimit(1)
                    }
                    Spacer()
                    Button(action: edit) {
                        Image(systemName: "square.and.pencil")
                            .font(.subheadline.bold())
                            .padding(9)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(PortfolioTheme.accent)
                    .background(PortfolioTheme.accent.opacity(0.1), in: Circle())

                    Button(role: .destructive, action: delete) {
                        Image(systemName: "trash.fill")
                            .font(.subheadline.bold())
                            .padding(9)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(PortfolioTheme.coral)
                    .background(PortfolioTheme.coral.opacity(0.1), in: Circle())
                }

                Divider()

                ForEach(fields, id: \.self) { field in
                    HStack(alignment: .top, spacing: 12) {
                        Text(field)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(PortfolioTheme.muted)
                            .frame(width: 86, alignment: .leading)
                        Text(document.fields[field]?.display ?? "")
                            .font(.system(.subheadline, design: .rounded, weight: .medium))
                            .foregroundStyle(PortfolioTheme.graphite)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .lineLimit(3)
                    }
                }
            }
        }
    }

    private var title: String {
        document.fields["title"]?.display ??
        document.fields["displayName"]?.display ??
        document.fields["email"]?.display ??
        document.fields["name"]?.display ??
        "Документ"
    }
}

private struct AdminEditSheet: View {
    let section: AdminSection
    let document: AdminDocument
    @Binding var draft: [String: String]
    let save: () -> Void
    let cancel: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    SurfaceCard {
                        VStack(alignment: .leading, spacing: 14) {
                            SectionHeader(
                                eyebrow: section.title,
                                title: "Редактирование",
                                subtitle: document.id
                            )
                            AdminFieldsForm(fields: section.fields, values: $draft)
                            PrimaryActionButton(
                                title: "Сохранить изменения",
                                systemImage: "checkmark.circle.fill",
                                isDisabled: draft.values.allSatisfy(\.isEmpty),
                                action: save
                            )
                        }
                    }
                }
                .padding(18)
            }
            .background(AppBackground())
            .navigationTitle("Документ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Закрыть", action: cancel)
                        .font(.system(.body, design: .rounded, weight: .bold))
                }
            }
        }
    }
}

private struct AdminFieldsForm: View {
    let fields: [String]
    @Binding var values: [String: String]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(fields, id: \.self) { field in
                AppTextField(
                    title: field,
                    systemImage: adminIcon(for: field),
                    text: Binding(
                        get: { values[field, default: ""] },
                        set: { values[field] = $0 }
                    ),
                    axis: isLongText(field) ? .vertical : .horizontal,
                    keyboardType: keyboardType(for: field),
                    lineLimit: isLongText(field) ? 3...7 : 1...1
                )
            }
        }
    }

    private func isLongText(_ field: String) -> Bool {
        field == "desc" || field == "message"
    }

    private func keyboardType(for field: String) -> UIKeyboardType {
        switch field {
        case "email":
            return .emailAddress
        case "sum":
            return .numberPad
        default:
            return .default
        }
    }
}

private func adminIcon(for field: String) -> String {
    switch field {
    case "email":
        return "at"
    case "desc", "message":
        return "text.alignleft"
    case "date", "createdAt", "startDate", "endDate":
        return "calendar"
    case "sum":
        return "rublesign.circle.fill"
    case "cover", "photoURL":
        return "photo.fill"
    case "link", "github":
        return "link"
    case "role":
        return "person.badge.key.fill"
    default:
        return "text.cursor"
    }
}
