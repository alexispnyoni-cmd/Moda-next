import Foundation
import SwiftUI
import Combine
import UIKit

final class AppStore: ObservableObject {

    @Published var garments: [Garment] = Persistence.load()
    @Published var outfits: [Outfit] = OutfitPersistence.load()
    @Published var wearLog: WearLog = WearLogPersistence.load()

    @Published var badgeStore: BadgeStore = BadgePersistence.load()

    // NEW: user photo used for local try-on / moodboard overlays
    @Published var userPhotoFilename: String? = UserPhotoPersistence.load()

    // MARK: - Streaks

    var streakStatus: StreakStatus {
        StreakEngine.status(from: wearLog)
    }

    var currentStreak: Int { streakStatus.current }
    var bestStreak: Int { streakStatus.best }

    // MARK: - Badges

    var unlockedBadgesSorted: [Badge] {
        Badge.allCases
            .sorted { $0.requiredStreak < $1.requiredStreak }
            .filter { badgeStore.unlocked.contains($0) }
    }

    // MARK: - Garments

    func addGarment(_ garment: Garment) {
        garments.insert(garment, at: 0)
        save()
    }

    func updateGarment(_ updated: Garment) {
        guard let idx = garments.firstIndex(where: { $0.id == updated.id }) else { return }
        garments[idx] = updated
        save()
    }

    func deleteGarment(id: UUID) {
        garments.removeAll { $0.id == id }

        // Also remove the garment from any outfits that reference it
        for i in outfits.indices {
            outfits[i].garmentIDs.removeAll { $0 == id }
        }

        save()
    }

    // MARK: - Outfits

    func addOutfit(_ outfit: Outfit) {
        outfits.insert(outfit, at: 0)
        save()
    }

    func updateOutfit(_ updated: Outfit) {
        guard let idx = outfits.firstIndex(where: { $0.id == updated.id }) else { return }
        outfits[idx] = updated
        save()
    }

    func deleteOutfit(id: UUID) {
        outfits.removeAll { $0.id == id }
        save()
    }

    // MARK: - Wear Logging

    func logGarmentWornToday(_ garmentID: UUID) {
        wearLog.logGarment(garmentID, on: Date())
        afterLog()
    }

    func logOutfitWornToday(_ outfit: Outfit) {
        wearLog.logOutfit(outfitID: outfit.id, garmentIDs: outfit.garmentIDs, on: Date())
        afterLog()
    }

    /// Manual logging = log a set of garments as a "look" without linking to a saved outfit
    func logManualOutfitWornToday(garmentIDs: [UUID]) {
        guard !garmentIDs.isEmpty else { return }
        wearLog.logOutfit(outfitID: nilUUIDMarker, garmentIDs: garmentIDs, on: Date())
        afterLog()
    }

    func daysSinceWorn(_ garmentID: UUID) -> Int? {
        wearLog.daysSinceWorn(for: garmentID)
    }

    func wornToday(_ garmentID: UUID) -> Bool {
        wearLog.wornToday(garmentID)
    }

    // MARK: - User Photo (Try-on / Moodboard)

    func setUserTryOnPhoto(_ image: UIImage) {
        // delete previous photo so we do not pile up files
        if let old = userPhotoFilename {
            UserPhotoStore.deleteFromDocuments(filename: old)
        }

        userPhotoFilename = UserPhotoStore.saveImageToDocuments(image)
        save()
    }

    func clearUserTryOnPhoto() {
        if let old = userPhotoFilename {
            UserPhotoStore.deleteFromDocuments(filename: old)
        }
        userPhotoFilename = nil
        save()
    }

    func loadUserTryOnUIImage() -> UIImage? {
        guard let filename = userPhotoFilename else { return nil }
        return UserPhotoStore.loadImageFromDocuments(filename: filename)
    }

    // MARK: - Post-log (unlock badges + save)

    private func afterLog() {
        unlockBadgesIfNeeded()
        save()
    }

    private func unlockBadgesIfNeeded() {
        let streak = currentStreak

        var unlockedAny = false
        for badge in Badge.allCases {
            if streak >= badge.requiredStreak && !badgeStore.unlocked.contains(badge) {
                badgeStore.unlocked.insert(badge)
                badgeStore.lastUnlockedAt = Date()
                unlockedAny = true
            }
        }

        if unlockedAny {
            BadgePersistence.save(badgeStore)
        }
    }

    /// We use a fixed UUID marker for manual logs (keeps decoding stable and avoids random noise).
    private var nilUUIDMarker: UUID {
        UUID(uuidString: "00000000-0000-0000-0000-000000000000")!
    }

    // MARK: - Save

    func save() {
        Persistence.save(garments)
        OutfitPersistence.save(outfits)
        WearLogPersistence.save(wearLog)
        BadgePersistence.save(badgeStore)

        // NEW
        UserPhotoPersistence.save(userPhotoFilename)
    }
}
