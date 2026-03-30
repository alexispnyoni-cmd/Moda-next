//
//  OutfitGeneratorEngine.swift
//  Moda
//

import Foundation

// MARK: - Season

enum Season: String, CaseIterable {
    case spring = "Spring"
    case summer = "Summer"
    case autumn = "Autumn"
    case winter = "Winter"

    var suitableKeywords: [String] {
        switch self {
        case .spring:
            return ["spring", "light", "linen", "cotton", "pastel", "floral", "trench", "denim jacket", "cardigan"]
        case .summer:
            return ["summer", "beach", "linen", "cotton", "sleeveless", "tank", "shorts", "sandal", "breathable", "floral", "light"]
        case .autumn:
            return ["autumn", "fall", "wool", "knit", "sweater", "jumper", "boots", "leather", "trench", "corduroy", "earth", "rust", "camel"]
        case .winter:
            return ["winter", "coat", "puffer", "down", "thick", "wool", "flannel", "boots", "turtleneck", "cashmere", "heavy", "warm"]
        }
    }

    var unsuitableKeywords: [String] {
        switch self {
        case .spring:
            return ["puffer", "heavy coat", "snow boots", "fur", "thermal"]
        case .summer:
            return ["puffer", "heavy coat", "turtleneck", "thick wool", "fur", "snow boots", "thermal"]
        case .autumn:
            return ["shorts", "tank top", "sleeveless", "bikini", "sandal", "flip flop"]
        case .winter:
            return ["shorts", "tank top", "sleeveless", "bikini", "sandal", "flip flop", "linen shorts"]
        }
    }
}

// MARK: - Occasion

enum Occasion: String {
    case casual = "Casual"
    case smart = "Smart Casual"
    case formal = "Formal"
    case sporty = "Active"
    case evening = "Evening"
    case beach = "Beach / Holiday"
}

// MARK: - Colour harmony

private enum ColourGroup: String {
    case neutral
    case warm
    case cool
    case earth
    case bright

    static func classify(_ text: String) -> ColourGroup {
        let t = text.lowercased()

        if t.containsAny(["black", "white", "grey", "gray", "beige", "cream", "ivory", "off-white", "navy", "camel"]) {
            return .neutral
        }
        if t.containsAny(["red", "orange", "yellow", "brown", "rust", "tan", "copper", "burgundy", "wine", "maroon", "mustard"]) {
            return .warm
        }
        if t.containsAny(["blue", "green", "purple", "violet", "lilac", "lavender", "teal", "pink", "rose", "mint", "sage"]) {
            return .cool
        }
        if t.containsAny(["olive", "khaki", "cargo", "earth", "stone", "military", "desert", "terracotta"]) {
            return .earth
        }
        if t.containsAny(["neon", "lime", "bright", "electric", "fluorescent", "hot pink"]) {
            return .bright
        }

        return .neutral
    }
}

private extension String {
    func containsAny(_ keywords: [String]) -> Bool {
        keywords.contains(where: { self.contains($0) })
    }
}

// MARK: - Engine

enum OutfitGeneratorEngine {

    static func generate(
        garments: [Garment],
        wearLog: WearLog,
        locks: SlotLocks,
        current: GeneratedLook? = nil,
        mood: StyleMood? = nil,
        season: Season? = nil,
        avoidRecentlyWornDays: Int = 2
    ) -> GeneratedLook {

        let tops = garments.filter { $0.category == .tops }
        let bottoms = garments.filter { $0.category == .bottoms }
        let dresses = garments.filter { $0.category == .dresses }
        let shoes = garments.filter { $0.category == .shoes }
        let outerwear = garments.filter { $0.category == .outerwear }
        let accessories = garments.filter { $0.category == .accessories }

        let recentlyWorn = SuggestionEngine.recentlyWornGarmentIDs(
            from: wearLog,
            within: avoidRecentlyWornDays
        )

        let activeSeason = season ?? currentSeason()

        func weight(for g: Garment, anchorColour: ColourGroup? = nil) -> Double {
            var w: Double = 1.0

            if g.isFavorite { w *= 1.8 }

            if let mood, let c = g.color?.lowercased() {
                if mood.preferredColorKeywords.contains(where: { c.contains($0) }) {
                    w *= 1.6
                }
            }

            let descriptor = ([g.name, g.color].compactMap { $0 })
                .joined(separator: " ")
                .lowercased()

            let seasonBoost = activeSeason.suitableKeywords.contains(where: { descriptor.contains($0) })
            let seasonPenalty = activeSeason.unsuitableKeywords.contains(where: { descriptor.contains($0) })

            if seasonBoost { w *= 1.55 }
            if seasonPenalty { w *= 0.25 }

            if let anchor = anchorColour, let c = g.color {
                let gGroup = ColourGroup.classify(c)
                if harmonise(anchor, gGroup) { w *= 1.45 }
                if clash(anchor, gGroup) { w *= 0.40 }
            }

            if mood?.prefersNotRecentlyWorn == true || mood == nil {
                if recentlyWorn.contains(g.id) { w *= 0.55 }
            }

            w *= Double.random(in: 0.90...1.10)

            return max(w, 0.05)
        }

        func weightedPick(_ list: [Garment], anchorColour: ColourGroup? = nil) -> Garment? {
            guard !list.isEmpty else { return nil }

            let weights = list.map { weight(for: $0, anchorColour: anchorColour) }
            let total = weights.reduce(0, +)

            guard total > 0 else { return list.randomElement() }

            var r = Double.random(in: 0..<total)
            for (i, w) in weights.enumerated() {
                r -= w
                if r <= 0 { return list[i] }
            }

            return list.last
        }

        func pickSmart(_ list: [Garment], anchorColour: ColourGroup? = nil) -> Garment? {
            guard !list.isEmpty else { return nil }
            let notRecent = list.filter { !recentlyWorn.contains($0.id) }
            let pool = notRecent.isEmpty ? list : notRecent
            return weightedPick(pool, anchorColour: anchorColour)
        }

        var look = current ?? GeneratedLook()
        let canDress = !dresses.isEmpty
        let canTwoPiece = !tops.isEmpty || !bottoms.isEmpty

        var anchorColour: ColourGroup? = nil

        if look.dressID == nil && look.topID == nil && look.bottomID == nil {
            if canDress && canTwoPiece {
                if Bool.random() {
                    if let d = pickSmart(dresses) {
                        look.dressID = d.id
                        anchorColour = d.color.map { ColourGroup.classify($0) }
                    }
                } else {
                    if let top = pickSmart(tops) {
                        look.topID = top.id
                        anchorColour = top.color.map { ColourGroup.classify($0) }
                    }
                    if let bottom = pickSmart(bottoms, anchorColour: anchorColour) {
                        look.bottomID = bottom.id
                    }
                }
            } else if canDress {
                if let d = pickSmart(dresses) {
                    look.dressID = d.id
                    anchorColour = d.color.map { ColourGroup.classify($0) }
                }
            } else {
                if let top = pickSmart(tops) {
                    look.topID = top.id
                    anchorColour = top.color.map { ColourGroup.classify($0) }
                }
                if let bottom = pickSmart(bottoms, anchorColour: anchorColour) {
                    look.bottomID = bottom.id
                }
            }
        } else {
            if look.dressID != nil {
                if !locks.dressLocked {
                    if let d = pickSmart(dresses) {
                        look.dressID = d.id
                        anchorColour = d.color.map { ColourGroup.classify($0) }
                    }
                }
                look.topID = nil
                look.bottomID = nil
            } else {
                if !locks.topLocked {
                    if let top = pickSmart(tops) {
                        look.topID = top.id
                        anchorColour = top.color.map { ColourGroup.classify($0) }
                    }
                }
                if !locks.bottomLocked {
                    look.bottomID = pickSmart(bottoms, anchorColour: anchorColour)?.id
                }
                look.dressID = nil
            }
        }

        if !locks.shoesLocked {
            look.shoesID = pickSmart(shoes, anchorColour: anchorColour)?.id
        }

        if !locks.layerLocked {
            let seasonLayerChance: Int
            switch activeSeason {
            case .winter: seasonLayerChance = 9
            case .autumn: seasonLayerChance = 7
            case .spring: seasonLayerChance = 5
            case .summer: seasonLayerChance = 2
            }

            let preferLess = mood?.prefersLessLayering == true
            let chance = preferLess ? min(seasonLayerChance - 2, 2) : seasonLayerChance

            if !outerwear.isEmpty && Int.random(in: 0..<10) < chance {
                look.outerwearID = pickSmart(outerwear, anchorColour: anchorColour)?.id
            } else {
                look.outerwearID = nil
            }
        }

        if !locks.finalLocked {
            let preferLess = mood?.prefersLessAccessories == true
            let chance = preferLess ? 3 : 7

            if !accessories.isEmpty && Int.random(in: 0..<10) < chance {
                look.accessoryID = pickSmart(accessories, anchorColour: anchorColour)?.id
            } else {
                look.accessoryID = nil
            }
        }

        return look
    }

    // MARK: - Season detection

    static func currentSeason() -> Season {
        let month = Calendar.current.component(.month, from: Date())

        switch month {
        case 9, 10, 11:
            return .spring
        case 12, 1, 2:
            return .summer
        case 3, 4, 5:
            return .autumn
        default:
            return .winter
        }
    }

    // MARK: - Occasion inference

    static func inferOccasion(look: GeneratedLook, garments: [UUID: Garment]) -> String {
        let pieces = [look.topID, look.bottomID, look.dressID, look.outerwearID, look.shoesID]
            .compactMap { $0 }
            .compactMap { garments[$0] }

        let descriptor = pieces
            .flatMap { [$0.name, $0.color].compactMap { $0 } }
            .joined(separator: " ")
            .lowercased()

        if descriptor.containsAny(["suit", "blazer", "dress shirt", "formal", "tie", "heel", "oxford", "gown", "tuxedo"]) {
            return "Formal"
        }
        if descriptor.containsAny(["gym", "sport", "jogger", "legging", "running", "trainer", "hoodie", "athletic", "active"]) {
            return "Active"
        }
        if descriptor.containsAny(["beach", "swim", "bikini", "sandal", "linen", "resort", "vacation"]) {
            return "Beach"
        }
        if descriptor.containsAny(["blazer", "chino", "smart", "button", "loafer", "polo"]) {
            return "Smart Casual"
        }
        if descriptor.containsAny(["evening", "cocktail", "midi", "satin", "velvet", "party", "out"]) {
            return "Evening"
        }

        return "Everyday"
    }

    // MARK: - Colour harmony rules

    private static func harmonise(_ a: ColourGroup, _ b: ColourGroup) -> Bool {
        if a == .neutral || b == .neutral { return true }
        if a == b { return true }
        if (a == .earth && b == .warm) || (a == .warm && b == .earth) { return true }
        if (a == .cool && b == .earth) || (a == .earth && b == .cool) { return true }
        return false
    }

    private static func clash(_ a: ColourGroup, _ b: ColourGroup) -> Bool {
        if a == .bright && b == .bright { return true }
        if (a == .warm && b == .cool) || (a == .cool && b == .warm) { return true }
        return false
    }
}
