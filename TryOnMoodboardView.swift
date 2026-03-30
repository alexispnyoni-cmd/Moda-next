import SwiftUI
import PhotosUI
import UIKit

struct TryOnMoodboardView: View {

    @EnvironmentObject private var store: AppStore

    // Board uses GeneratedLook slots so it plugs into your existing world
    @State private var boardLook = GeneratedLook()

    // Photo storage (filename persisted)
    @AppStorage("tryon_user_photo_filename") private var userPhotoFilename: String = ""
    @State private var pickedPhotoItem: PhotosPickerItem?
    @State private var userUIImage: UIImage?

    // Photo pan + zoom (session only)
    @State private var photoScale: CGFloat = 1.0
    @State private var photoOffset: CGSize = .zero

    // Picker sheet
    @State private var showPicker = false

    // Save
    @State private var showSaveName = false
    @State private var saveName: String = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {

                header

                // Photo canvas
                canvas

                // Slots
                slotsGrid

                // Actions
                actionsRow
            }
            .padding(16)
        }
        .navigationTitle("Moodboard")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            if userUIImage == nil {
                userUIImage = TryOnPhotoStore.load(filename: userPhotoFilename)
            }
        }
        .onChange(of: pickedPhotoItem) { _, newItem in
            guard let newItem else { return }
            Task { await loadPickedPhoto(newItem) }
        }
        .sheet(isPresented: $showPicker) {
            MoodboardGarmentPickerSheet(
                garments: store.garments,
                initialSelection: [],
                onDone: { ids in
                    applyPickedGarments(ids)
                    showPicker = false
                },
                onCancel: {
                    showPicker = false
                }
            )
        }
        .alert("Save look", isPresented: $showSaveName) {
            TextField("Name", text: $saveName)
            Button("Save") { saveMoodboardAsOutfit() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Save this board as an outfit.")
        }
    }

    private var header: some View {
        GlowBox {
            VStack(alignment: .leading, spacing: 10) {
                Text("Build a look visually.")
                    .font(.system(size: 16, weight: .semibold))

                Text("Add your photo if you want, then drop pieces into slots. It stays organised, not chaos.")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    PhotosPicker(selection: $pickedPhotoItem, matching: .images) {
                        HStack(spacing: 8) {
                            Image(systemName: "person.crop.rectangle")
                            Text(userUIImage == nil ? "Add photo" : "Change photo")
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        showPicker = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus")
                            Text("Add from closet")
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
            }
        }
    }

    private var canvas: some View {
        GlowBox {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                            .allowsHitTesting(false)
                    )
                    .frame(height: 260)

                if let img = userUIImage {
                    GeometryReader { geo in
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill() // ✅ no squish
                            .scaleEffect(photoScale)
                            .offset(photoOffset)
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .gesture(photoGestures(in: geo.size))
                    }
                    .frame(height: 260)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "person.crop.square")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Text("No photo yet")
                            .font(.system(size: 13, weight: .semibold))
                        Text("Add one so we can build looks on you.")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .allowsHitTesting(false)
                }
            }
        }
    }

    private func photoGestures(in size: CGSize) -> some Gesture {
        let drag = DragGesture()
            .onChanged { value in
                photoOffset = value.translation
            }

        let magnify = MagnificationGesture()
            .onChanged { value in
                photoScale = max(1.0, min(value, 2.5))
            }

        return drag.simultaneously(with: magnify)
    }

    private var slotsGrid: some View {
        GlowBox {
            VStack(alignment: .leading, spacing: 12) {
                Text("Slots")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    slotCard(title: "Top", systemImage: "tshirt", selectedID: boardLook.topID) { boardLook.topID = nil }
                    slotCard(title: "Dress", systemImage: "sparkles", selectedID: boardLook.dressID) { boardLook.dressID = nil }

                    slotCard(title: "Bottom", systemImage: "figure.walk", selectedID: boardLook.bottomID) { boardLook.bottomID = nil }
                    slotCard(title: "Shoes", systemImage: "shoe", selectedID: boardLook.shoesID) { boardLook.shoesID = nil }

                    slotCard(title: "Layer", systemImage: "wind", selectedID: boardLook.outerwearID) { boardLook.outerwearID = nil }
                    slotCard(title: "Accessory", systemImage: "bag", selectedID: boardLook.accessoryID) { boardLook.accessoryID = nil }
                }

                Text("Tip: Use “Add from closet” to pick items, then the board will auto-place them into slots.")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(.top, 6)
            }
        }
    }

    private func slotCard(title: String, systemImage: String, selectedID: UUID?, onClear: @escaping () -> Void) -> some View {
        let name = selectedID.flatMap { id in store.garments.first(where: { $0.id == id })?.name }

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .semibold))
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                if selectedID != nil {
                    Button {
                        onClear()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }

            if let name {
                Text(name)
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(1)
            } else {
                Text("Drop or add an item")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 84, alignment: .topLeading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                .allowsHitTesting(false)
        )
    }

    private var actionsRow: some View {
        HStack(spacing: 10) {
            Button {
                clearBoard()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "trash")
                    Text("Clear")
                }
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Button {
                removePhoto()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "photo")
                    Text("Remove photo")
                }
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)

            Spacer()

            Button {
                saveName = suggestedName()
                showSaveName = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "square.and.arrow.down")
                    Text("Save look")
                }
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 2)
    }

    // MARK: - Photo

    private func loadPickedPhoto(_ item: PhotosPickerItem) async {
        do {
            if let data = try await item.loadTransferable(type: Data.self),
               let img = UIImage(data: data) {

                // reset transforms
                photoScale = 1.0
                photoOffset = .zero

                // delete old
                if !userPhotoFilename.isEmpty {
                    TryOnPhotoStore.delete(filename: userPhotoFilename)
                    userPhotoFilename = ""
                }

                // save new
                let filename = try TryOnPhotoStore.save(image: img)
                userPhotoFilename = filename
                userUIImage = img
            }
        } catch {
            // if it fails, just silently ignore for now
        }
    }

    private func removePhoto() {
        if !userPhotoFilename.isEmpty {
            TryOnPhotoStore.delete(filename: userPhotoFilename)
            userPhotoFilename = ""
        }
        userUIImage = nil
        photoScale = 1.0
        photoOffset = .zero
    }

    // MARK: - Closet selection

    private func applyPickedGarments(_ ids: Set<UUID>) {
        let picked = store.garments.filter { ids.contains($0.id) }

        // simple auto-placement by category
        for g in picked {
            switch g.category {
            case .tops: boardLook.topID = g.id
            case .bottoms: boardLook.bottomID = g.id
            case .dresses: boardLook.dressID = g.id
            case .shoes: boardLook.shoesID = g.id
            case .outerwear: boardLook.outerwearID = g.id
            case .accessories: boardLook.accessoryID = g.id
            case .other: break
            }
        }
    }

    // MARK: - Save

    private func saveMoodboardAsOutfit() {
        let trimmed = saveName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let ids = boardLook.allGarmentIDs
        guard !ids.isEmpty else { return }

        store.addOutfit(Outfit(name: trimmed, garmentIDs: ids))
    }

    private func suggestedName() -> String {
        "Moodboard look"
    }

    // MARK: - Clear

    private func clearBoard() {
        boardLook = GeneratedLook()
    }
}
