import Foundation

/// One wear record (an outfit worn on a date)
struct WearEvent: Identifiable, Codable, Equatable {
    let id: UUID
    var wornOn: Date
    var garmentIDs: [UUID]
    var outfitID: UUID?

    init(
        id: UUID = UUID(),
        wornOn: Date = Date(),
        garmentIDs: [UUID],
        outfitID: UUID? = nil
    ) {
        self.id = id
        self.wornOn = wornOn
        self.garmentIDs = garmentIDs
        self.outfitID = outfitID
    }
}

struct WearLog: Codable {
    var events: [WearEvent] = []

    // MARK: - Logging

    mutating func logGarment(_ garmentID: UUID, on date: Date = Date()) {
        let day = date.stripTime()
        events.insert(
            WearEvent(wornOn: day, garmentIDs: [garmentID], outfitID: nil),
            at: 0
        )
    }

    mutating func logOutfit(outfitID: UUID, garmentIDs: [UUID], on date: Date = Date()) {
        let day = date.stripTime()
        events.insert(
            WearEvent(wornOn: day, garmentIDs: garmentIDs, outfitID: outfitID),
            at: 0
        )
    }

    // MARK: - Queries

    func lastWornDate(for garmentID: UUID) -> Date? {
        for e in events {
            if e.garmentIDs.contains(garmentID) {
                return e.wornOn
            }
        }
        return nil
    }

    func daysSinceWorn(for garmentID: UUID, now: Date = Date()) -> Int? {
        guard let last = lastWornDate(for: garmentID) else { return nil }
        let start = last.stripTime()
        let end = now.stripTime()
        return Calendar.current.dateComponents([.day], from: start, to: end).day
    }

    func wornToday(_ garmentID: UUID, now: Date = Date()) -> Bool {
        guard let days = daysSinceWorn(for: garmentID, now: now) else { return false }
        return days == 0
    }

    /// ✅ How many times a garment appears in wear history
    func count(for garmentID: UUID) -> Int {
        events.filter { $0.garmentIDs.contains(garmentID) }.count
    }
}

// MARK: - Helpers

private extension Date {
    func stripTime() -> Date {
        Calendar.current.startOfDay(for: self)
    }
}
