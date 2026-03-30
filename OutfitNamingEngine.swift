import Foundation

enum OutfitNamingEngine {

    static func generateName(for outfit: Outfit, garments: [Garment]) -> String {

        let map = Dictionary(uniqueKeysWithValues: garments.map { ($0.id, $0) })
        let items = outfit.garmentIDs.compactMap { map[$0] }

        guard !items.isEmpty else { return "Outfit" }

        let categories = items.map { $0.category }
        let colors = items.compactMap { $0.color?.trimmingCharacters(in: .whitespacesAndNewlines) }
                           .filter { !$0.isEmpty }

        // Basic patterns

        if categories.contains(.dresses) {
            if let color = colors.first {
                return "\(capitalize(color)) Dress Look"
            }
            return "Dress Look"
        }

        let hasTop = categories.contains(.tops) || categories.contains(.outerwear)
        let hasBottom = categories.contains(.bottoms)
        let hasShoes = categories.contains(.shoes)

        var parts: [String] = []

        if hasTop, let topColor = colorForCategory(.tops, items: items) {
            parts.append("\(capitalize(topColor)) Top")
        }

        if hasBottom, let bottomColor = colorForCategory(.bottoms, items: items) {
            parts.append("\(capitalize(bottomColor)) Bottom")
        }

        if hasShoes {
            parts.append("Shoes")
        }

        if parts.count >= 2 {
            return parts.prefix(2).joined(separator: " + ")
        }

        if parts.count == 1 {
            return parts[0]
        }

        // Fallbacks
        if hasTop && hasBottom {
            return "Top + Bottom Look"
        }

        return "Outfit"
    }

    private static func colorForCategory(_ category: Garment.Category, items: [Garment]) -> String? {
        items.first(where: { $0.category == category })?.color
    }

    private static func capitalize(_ string: String) -> String {
        string.prefix(1).uppercased() + string.dropFirst()
    }
}
