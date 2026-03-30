import Foundation

struct SuggestionEngine {

    /// Returns garmentIDs that were worn within the last `days` days (including today).
    static func recentlyWornGarmentIDs(from wearLog: WearLog, within days: Int) -> Set<UUID> {
        let cutoff =
            Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()

        var set: Set<UUID> = []

        for event in wearLog.events where event.wornOn >= cutoff {
            for g in event.garmentIDs {
                set.insert(g)
            }
        }
        return set
    }

    /// Human-friendly badge text for "worn too recently" vibes.
    static func wornBadgeText(days: Int) -> String {
        switch days {
        case 0: return "Worn today"
        case 1: return "Worn 1 day ago"
        default: return "Worn \(days) days ago"
        }
    }
}
