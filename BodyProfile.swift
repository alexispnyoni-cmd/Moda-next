//
//  BodyProfile.swift
//  Moda
//

import Foundation

struct BodyProfile: Codable, Equatable {
    enum GenderPreset: String, Codable, CaseIterable, Identifiable {
        case feminine = "Feminine"
        case masculine = "Masculine"
        var id: String { rawValue }
    }

    enum HeightPreset: String, Codable, CaseIterable, Identifiable {
        case short = "Short"
        case average = "Average"
        case tall = "Tall"
        var id: String { rawValue }
    }

    enum BuildPreset: String, Codable, CaseIterable, Identifiable {
        case slim = "Slim"
        case athletic = "Athletic"
        case curvy = "Curvy"
        case stocky = "Stocky"
        var id: String { rawValue }
    }

    var gender: GenderPreset = .feminine
    var height: HeightPreset = .average
    var build: BuildPreset = .athletic

    // -1 ... 1
    var shoulders: Double = 0
    var waist: Double = 0
    var hips: Double = 0

    static let `default` = BodyProfile()

    // MARK: - Derived helpers for mannequin shaping

    var heightScale: Double {
        switch height {
        case .short: return 0.92
        case .average: return 1.0
        case .tall: return 1.10
        }
    }

    var buildScale: Double {
        switch build {
        case .slim: return 0.94
        case .athletic: return 1.0
        case .curvy: return 1.06
        case .stocky: return 1.10
        }
    }

    var shoulderBias: Double {
        let genderBase: Double = (gender == .masculine) ? 0.08 : -0.02
        return clamp(genderBase + shoulders * 0.18)
    }

    var waistBias: Double {
        let genderBase: Double = (gender == .feminine) ? -0.08 : -0.02
        return clamp(genderBase + waist * 0.16)
    }

    var hipBias: Double {
        let genderBase: Double = (gender == .feminine) ? 0.10 : 0.00
        return clamp(genderBase + hips * 0.18)
    }

    private func clamp(_ value: Double) -> Double {
        max(-0.25, min(0.25, value))
    }
}
