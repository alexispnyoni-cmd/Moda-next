//
//  Badge.swift
//  Moda
//
//  Created by Alexis on 2026/02/23.
//


import Foundation

enum Badge: String, CaseIterable, Identifiable, Codable {
    case streak3
    case streak7
    case streak14
    case streak30
    case streak60
    case streak100

    var id: String { rawValue }

    var title: String {
        switch self {
        case .streak3: return "3-Day Flame"
        case .streak7: return "7-Day Heat"
        case .streak14: return "14-Day Grind"
        case .streak30: return "30-Day Icon"
        case .streak60: return "60-Day Legend"
        case .streak100: return "100-Day Myth"
        }
    }

    var requiredStreak: Int {
        switch self {
        case .streak3: return 3
        case .streak7: return 7
        case .streak14: return 14
        case .streak30: return 30
        case .streak60: return 60
        case .streak100: return 100
        }
    }

    var systemImage: String {
        switch self {
        case .streak3: return "flame"
        case .streak7: return "flame.fill"
        case .streak14: return "sparkles"
        case .streak30: return "crown.fill"
        case .streak60: return "trophy.fill"
        case .streak100: return "star.circle.fill"
        }
    }
}