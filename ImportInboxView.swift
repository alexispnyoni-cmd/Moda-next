import SwiftUI
import UIKit

struct ImportDraft: Identifiable, Equatable {
    let id: UUID
    var image: UIImage
    var name: String
    var category: Garment.Category
    var color: String
    var isFavorite: Bool

    init(
        id: UUID = UUID(),
        image: UIImage,
        name: String,
        category: Garment.Category = .other,
        color: String = "",
        isFavorite: Bool = false
    ) {
        self.id = id
        self.image = image
        self.name = name
        self.category = category
        self.color = color
        self.isFavorite = isFavorite
    }
}

struct ImportInboxView: View {

    @Environment(\.dismiss) private var dismiss

    @State var drafts: [ImportDraft]
    let onSaveAll: ([ImportDraft]) -> Void

    @State private var selectedCategoryForAll: Garment.Category = .other
    @State private var showApplyAll = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {

                    HStack {
                        Text("Imported \(drafts.count)")
                            .font(.system(size: 18, weight: .semibold))
                        Spacer()
                        Button("Apply to all") { showApplyAll = true }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 320), spacing: 14)], spacing: 14) {
                        ForEach($drafts) { $draft in
                            DraftCard(draft: $draft) {
                                deleteDraft(draft.id)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color.clear)
            .navigationTitle("Inbox")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSaveAll(drafts)
                        dismiss()
                    }
                    .disabled(drafts.isEmpty)
                }
            }
            .confirmationDialog("Apply to all items", isPresented: $showApplyAll, titleVisibility: .visible) {
                Button("Set category to \(selectedCategoryForAll.rawValue)") {
                    for i in drafts.indices {
                        drafts[i].category = selectedCategoryForAll
                    }
                }

                Button("Mark all as favourites") {
                    for i in drafts.indices { drafts[i].isFavorite = true }
                }

                Button("Unfavourite all") {
                    for i in drafts.indices { drafts[i].isFavorite = false }
                }

                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Tip: choose a category from the picker on any card, then use ‘Apply to all’.")
            }
        }
    }

    private func deleteDraft(_ id: UUID) {
        withAnimation(.snappy) {
            drafts.removeAll { $0.id == id }
        }
    }
}

private struct DraftCard: View {

    @Binding var draft: ImportDraft
    var onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
                        )

                    Image(uiImage: draft.image)
                        .resizable()
                        .scaledToFit()
                        .padding(10)
                }
                .frame(width: 96, height: 96)

                VStack(alignment: .leading, spacing: 10) {

                    TextField("Name", text: $draft.name)
                        .font(.system(size: 15, weight: .semibold))
                        .textInputAutocapitalization(.words)

                    Picker("Category", selection: $draft.category) {
                        ForEach(Garment.Category.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                    .pickerStyle(.menu)

                    TextField("Colour (optional)", text: $draft.color)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                        .textInputAutocapitalization(.never)
                }

                Spacer()

                VStack(spacing: 10) {
                    Button {
                        draft.isFavorite.toggle()
                    } label: {
                        Image(systemName: draft.isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.primary)
                            .padding(10)
                            .background(.thinMaterial)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)

                    Button(role: .destructive) {
                        onDelete()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.red)
                            .padding(10)
                            .background(.thinMaterial)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
        )
    }
}
