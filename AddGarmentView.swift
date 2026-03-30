import SwiftUI
import PhotosUI
import UIKit

struct AddGarmentView: View {

    @Environment(\.dismiss) private var dismiss

    let onSave: (Garment) -> Void

    @State private var name: String = ""
    @State private var category: Garment.Category = .other
    @State private var color: String = ""

    @State private var pickedImage: UIImage? = nil
    @State private var showingSinglePicker = false

    // Bulk picker items
    @State private var bulkItems: [PhotosPickerItem] = []
    @State private var isImportingBulk = false

    // Inbox
    @State private var showInbox = false
    @State private var inboxDrafts: [ImportDraft] = []

    var body: some View {
        NavigationStack {
            Form {
                Section("Photo") {
                    if let pickedImage {
                        Image(uiImage: pickedImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 260)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .padding(.vertical, 6)
                    } else {
                        Text("No photo selected")
                            .foregroundStyle(.secondary)
                    }

                    Button {
                        showingSinglePicker = true
                    } label: {
                        Text(pickedImage == nil ? "Choose Photo" : "Change Photo")
                    }

                    PhotosPicker(
                        selection: $bulkItems,
                        maxSelectionCount: 80,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        Text("Bulk Import Photos")
                    }
                    .disabled(isImportingBulk)
                }

                Section("Details") {
                    TextField("Name", text: $name)

                    Picker("Category", selection: $category) {
                        ForEach(Garment.Category.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }

                    TextField("Colour (optional)", text: $color)
                }

                if isImportingBulk {
                    Section {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("Preparing inbox…")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Add Garment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await saveSingle() }
                    }
                    .disabled(pickedImage == nil || name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .photosPicker(isPresented: $showingSinglePicker, selection: Binding(
                get: { nil },
                set: { item in
                    if let item { Task { await loadSingle(item) } }
                }
            ), matching: .images)
            .onChange(of: bulkItems) { _, newItems in
                guard !newItems.isEmpty else { return }
                Task { await prepareInbox(from: newItems) }
            }
            .sheet(isPresented: $showInbox) {
                ImportInboxView(drafts: inboxDrafts) { drafts in
                    saveDrafts(drafts)
                }
            }
        }
    }

    // MARK: - Single

    private func loadSingle(_ item: PhotosPickerItem) async {
        if let data = try? await item.loadTransferable(type: Data.self),
           let ui = UIImage(data: data) {
            pickedImage = ui
        }
    }

    private func saveSingle() async {
        guard let img = pickedImage else { return }

        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedColor = color.trimmingCharacters(in: .whitespacesAndNewlines)
        let colorValue = trimmedColor.isEmpty ? nil : trimmedColor

        // ✅ background removal (your new chroma key one)
        let processed = BackgroundRemover.removeBackground(from: img) ?? img

        let filename = ImageStore.savePNG(processed)

        let garment = Garment(
            name: trimmedName,
            category: category,
            color: colorValue,
            imageFilename: filename,
            isFavorite: false
        )

        onSave(garment)
        dismiss()
    }

    // MARK: - Bulk -> Inbox

    private func prepareInbox(from items: [PhotosPickerItem]) async {
        isImportingBulk = true
        defer {
            isImportingBulk = false
            bulkItems = []
        }

        var drafts: [ImportDraft] = []
        drafts.reserveCapacity(items.count)

        var counter = 1

        for item in items {
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let ui = UIImage(data: data) else { continue }

            let processed = BackgroundRemover.removeBackground(from: ui) ?? ui

            drafts.append(
                ImportDraft(
                    image: processed,
                    name: "New Item \(counter)",
                    category: .other,
                    color: "",
                    isFavorite: false
                )
            )
            counter += 1
        }

        await MainActor.run {
            inboxDrafts = drafts
            showInbox = true
        }
    }

    private func saveDrafts(_ drafts: [ImportDraft]) {
        for d in drafts {
            let trimmedName = d.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let finalName = trimmedName.isEmpty ? "New Item" : trimmedName

            let trimmedColor = d.color.trimmingCharacters(in: .whitespacesAndNewlines)
            let colorValue = trimmedColor.isEmpty ? nil : trimmedColor

            let filename = ImageStore.savePNG(d.image)

            let garment = Garment(
                name: finalName,
                category: d.category,
                color: colorValue,
                imageFilename: filename,
                isFavorite: d.isFavorite
            )

            onSave(garment)
        }
    }
}
