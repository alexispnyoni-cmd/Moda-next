import SwiftUI

struct GarmentCardView: View {
    let garment: Garment
    let isSelected: Bool

    init(garment: Garment, isSelected: Bool = false) {
        self.garment = garment
        self.isSelected = isSelected
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            ZStack(alignment: .topTrailing) {

                GlassCard(cornerRadius: 18) {
                    ZStack {
                        // Neutral backdrop so non-cutout photos still look premium
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color(.systemGray6))
                            .opacity(0.55)

                        // Soft plinth/glow
                        Ellipse()
                            .fill(.thinMaterial)
                            .frame(width: 140, height: 30)
                            .blur(radius: 12)
                            .opacity(0.30)
                            .offset(y: 72)

                        if let file = garment.imageFilename,
                           let img = ImageStore.load(file) {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFit()
                                .padding(18)
                        } else {
                            Image(systemName: "tshirt")
                                .font(.system(size: 28, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(height: 240)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(isSelected ? Color.primary.opacity(0.6) : .clear, lineWidth: 2)
                )

                if garment.isFavorite {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.primary)
                        .padding(10)
                        .background(.thinMaterial)
                        .clipShape(Circle())
                        .padding(10)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(garment.name)
                    .font(.system(size: 16, weight: .semibold))
                    .lineLimit(1)

                Text(garment.category.rawValue)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 2)
        }
    }
}
