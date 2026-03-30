//
//  StyleMood.swift
//  Moda
//
//  Created by Alexis on 2026/02/25.
//


import Foundation

enum StyleMood: String, CaseIterable, Identifiable, Codable {
    case confident = "Confident"
    case chill = "Chill"
    case soft = "Soft"
    case clean = "Clean"
    case mainCharacter = "Main character"
    case date = "Date"
    case lowEffort = "Low effort"

    var id: String { rawValue }

    // Simple keyword-based colour bias
    var preferredColorKeywords: [String] {
        switch self {
        case .soft:
            return ["white", "cream", "beige", "tan", "pink", "pastel", "light", "ivory"]
        case .confident:
            return ["black", "navy", "red", "burgundy", "dark", "charcoal"]
        case .clean:
            return ["white", "black", "grey", "navy", "cream"]
        case .chill:
            return ["grey", "blue", "denim", "black", "navy"]
        case .mainCharacter:
            return ["red", "black", "white", "gold", "silver"]
        case .date:
            return ["red", "black", "burgundy", "pink", "white"]
        case .lowEffort:
            return ["grey", "black", "navy", "white"]
        }
    }

    // Optional behaviour knobs
    var prefersLessAccessories: Bool { self == .lowEffort }
    var prefersLessLayering: Bool { self == .lowEffort }
    var prefersNotRecentlyWorn: Bool { self == .mainCharacter }
}