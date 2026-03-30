import SwiftUI
import UIKit

struct EditGarmentView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var category: Garment.Category
    @State private var color: String
    @State private var pickedImage: UIImage?
    @State private var showingPicker = false

    private let original: Garment
    var onSave: (Garment) -> Void

    init(garment: Garment, onSave: @escaping (Garment) -> Void) {
        self.original = garment
        self.onSave = onSave
        _name = State(initialValue: garment.name)
        _category = State(initialValue: garment.category)
        _color = State(initialValue: garment.color ?? "")
        if let file = garment.imageFilename, let img = ImageStore.load(file) {
            _pickedImage = State(initialValue: img)
        } else {
            _pickedImage = State(initialValue: nil)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button {
                        showingPicker = true
                    } label: {
                        HStack(spacing: 12) {
                            if let img = pickedImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 56, height: 56)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            } else {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(.ultraThinMaterial)
                                    .frame(width: 56, height: 56)
                                    .overlay(Image(systemName: "camera.fill"))
                            }
                            Text("Change photo")
                        }
                    }
                }

                Section("Details") {
                    TextField("Garment name", text: $name)

                    Picker("Category", selection: $category) {
                        ForEach(Garment.Category.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }

                    TextField("Colour (optional)", text: $color)
                }
            }
            .navigationTitle("Edit")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }

                        let newFilename: String?
                        if let img = pickedImage {
                            newFilename = ImageStore.savePNG(img) ?? original.imageFilename
                        } else {
                            newFilename = original.imageFilename
                        }

                        let updated = Garment(
                            id: original.id,
                            name: trimmed,
                            category: category,
                            color: color.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : color,
                            imageFilename: newFilename
                        )

                        onSave(updated)
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingPicker) {
                PhotoPicker(image: $pickedImage)
            }
        }
    }
}
