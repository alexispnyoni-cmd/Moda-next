import SwiftUI
import UIKit

struct GarmentDetailView: View {

    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    let garment: Garment
    let onUpdate: (Garment) -> Void
    let onDelete: () -> Void

    @State private var working: Garment
    @State private var confirmDelete = false

    init(garment: Garment,
         onUpdate: @escaping (Garment) -> Void,
         onDelete: @escaping () -> Void) {
        self.garment = garment
        self.onUpdate = onUpdate
        self.onDelete = onDelete
        _working = State(initialValue: garment)
    }

    private var uiImage: UIImage? {
        guard let f = working.imageFilename else { return nil }
        return ImageStore.load(f)
    }

    private var glowTint: Color {
        guard let uiImage else { return .white }
        return DominantColor.glowTint(from: uiImage)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {

                // ✨ HERO GLOW BOX (colour-reactive)
                GlowBox {
                    VStack(spacing: 14) {

                        ZStack {
                            RoundedRectangle(cornerRadius: Theme.smallRadius, style: .continuous)
                                .fill(.thinMaterial)

                            if let uiImage {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFit()
                                    .padding(20)
                            } else {
                                Image(systemName: "photo")
                                    .font(.system(size: 32, weight: .semibold))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 340)

                        HStack(spacing: 10) {
                            Text(working.name)
                                .font(.system(size: 22, weight: .semibold))
                                .lineLimit(1)

                            Spacer()

                            Button {
                                working.isFavorite.toggle()
                                onUpdate(working)
                            } label: {
                                Image(systemName: working.isFavorite ? "heart.fill" : "heart")
                                    .font(.system(size: 16, weight: .semibold))
                                    .padding(10)
                                    .background(.thinMaterial)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                // Subtle colour-reactive glow (Apple TV vibes, not nightclub)
                .shadow(color: glowTint.opacity(0.22), radius: 26, x: 0, y: 18)
                .shadow(color: glowTint.opacity(0.10), radius: 44, x: 0, y: 30)

                // ✅ BUILD AROUND THIS
                NavigationLink {
                    StyleMeView(startWithGarmentID: working.id)
                        .environmentObject(store)
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 14, weight: .semibold))

                        Text("Build outfits with this")
                            .font(.system(size: 14, weight: .semibold))

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)

                // Clean detail section (no glow overload)
                VStack(alignment: .leading, spacing: 16) {

                    detailRow(title: "Category",
                              value: working.category.rawValue)

                    detailRow(title: "Colour",
                              value: (working.color?.isEmpty == false ? working.color! : "Not set"))

                    Divider().opacity(0.25)

                    Text("Quick edit")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.secondary)

                    TextField("Name", text: $working.name)
                        .textInputAutocapitalization(.words)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(.thinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.smallRadius, style: .continuous))

                    Picker("Category", selection: $working.category) {
                        ForEach(Garment.Category.allCases) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                    .pickerStyle(.menu)

                    TextField("Colour (optional)", text: Binding(
                        get: { working.color ?? "" },
                        set: { working.color = $0 }
                    ))
                    .textInputAutocapitalization(.never)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(.thinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.smallRadius, style: .continuous))

                    HStack(spacing: 12) {

                        GlassButton(title: "Save changes",
                                    systemImage: "checkmark.circle.fill") {
                            onUpdate(working)
                        }

                        GlassButton(title: "Delete",
                                    systemImage: "trash",
                                    isDestructive: true) {
                            confirmDelete = true
                        }
                    }
                }
                .padding(18)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                )
            }
            .padding(Theme.screenPadding)
        }
        .background(Color.clear)
        .navigationTitle("Garment")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Delete this garment?",
                            isPresented: $confirmDelete,
                            titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                onDelete()
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        }
    }

    private func detailRow(title: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 80, alignment: .leading)

            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.primary)

            Spacer()
        }
    }
}
