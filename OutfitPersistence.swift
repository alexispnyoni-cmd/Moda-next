import Foundation

struct OutfitPersistence {
    private static let key = "moda_outfits"

    static func save(_ outfits: [Outfit]) {
        do {
            let data = try JSONEncoder().encode(outfits)
            UserDefaults.standard.set(data, forKey: key)
        } catch {
            // quiet fail, no drama
        }
    }

    static func load() -> [Outfit] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        do {
            return try JSONDecoder().decode([Outfit].self, from: data)
        } catch {
            return []
        }
    }
}
