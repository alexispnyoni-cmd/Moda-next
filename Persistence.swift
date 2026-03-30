import Foundation

struct Persistence {

    private static let key = "moda_garments"

    static func save(_ garments: [Garment]) {
        do {
            let data = try JSONEncoder().encode(garments)
            UserDefaults.standard.set(data, forKey: key)
        } catch {
            // Keep it simple: no crash, no drama.
        }
    }

    static func load() -> [Garment] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [] }
        do {
            return try JSONDecoder().decode([Garment].self, from: data)
        } catch {
            return []
        }
    }
}
