//
//  HiddenGem.swift
//  Moda
//
//  Created by Alexis on 2026/02/23.
//


import Foundation

struct HiddenGem: Identifiable {
    let garment: Garment
    let daysSinceWorn: Int?
    var id: UUID { garment.id }
}

enum HiddenGemsEngine {

    static func generate(
        garments: [Garment],
        wearLog: WearLog,
        limit: Int = 3
    ) -> [HiddenGem] {

        guard !garments.isEmpty else { return [] }

        let today = Calendar.current.startOfDay(for: Date())

        let scored: [(Garment, Int?, Double)] = garments.map { garment in

            let daysSince = wearLog.daysSinceWorn(for: garment.id)

            // Score logic
            var score: Double = 0

            // Never show something worn today
            if let d = daysSince, d == 0 {
                score -= 1000
            }

            // Prioritize items not worn recently
            if let d = daysSince {
                score += Double(d) * 1.5
            } else {
                // Never worn? Big bonus.
                score += 30
            }

            // Low usage boost
            let wearCount = wearLog.count(for: garment.id)
            score += Double(max(0, 10 - wearCount))

            // Slight favourite boost
            if garment.isFavorite {
                score += 3
            }

            return (garment, daysSince, score)
        }

        return scored
            .sorted { $0.2 > $1.2 }
            .prefix(limit)
            .map { HiddenGem(garment: $0.0, daysSinceWorn: $0.1) }
    }
}