import Foundation

struct Outfit: Identifiable, Codable {
    let id: UUID
    var name: String
    var garmentIDs: [UUID]
    var createdAt: Date
    var plannedDate: Date?

    init(
        id: UUID = UUID(),
        name: String,
        garmentIDs: [UUID],
        createdAt: Date = Date(),
        plannedDate: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.garmentIDs = garmentIDs
        self.createdAt = createdAt
        self.plannedDate = plannedDate
    }
}
