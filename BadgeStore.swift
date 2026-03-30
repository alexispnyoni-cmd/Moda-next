//
//  BadgeStore.swift
//  Moda
//
//  Created by Alexis on 2026/02/23.
//


import Foundation

struct BadgeStore: Codable {
    var unlocked: Set<Badge> = []
    var lastUnlockedAt: Date? = nil
}