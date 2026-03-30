import Foundation

struct Garment: Identifiable, Codable {
    let id: UUID
    var name: String
    var category: Category
    var color: String?
    var imageFilename: String?
    var isFavorite: Bool

    init(
        id: UUID = UUID(),
        name: String,
        category: Category,
        color: String? = nil,
        imageFilename: String? = nil,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.color = color
        self.imageFilename = imageFilename
        self.isFavorite = isFavorite
    }

    enum Category: String, Codable, CaseIterable, Identifiable {
        case tops = "Tops"
        case bottoms = "Bottoms"
        case dresses = "Dresses"
        case outerwear = "Outerwear"
        case shoes = "Shoes"
        case accessories = "Accessories"
        case other = "Other"

        var id: String { rawValue }
    }

    // Backwards compatible decoding (old saved garments won't have isFavorite)
    private enum CodingKeys: String, CodingKey {
        case id, name, category, color, imageFilename, isFavorite
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        category = try c.decode(Category.self, forKey: .category)
        color = try c.decodeIfPresent(String.self, forKey: .color)
        imageFilename = try c.decodeIfPresent(String.self, forKey: .imageFilename)
        isFavorite = try c.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
    }
}
