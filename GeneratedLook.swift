//
//  GeneratedLook.swift
//  Moda
//
//  Created by Alexis on 2026/02/28.
//

import Foundation

struct GeneratedLook: Equatable {
    var topID: UUID?
    var bottomID: UUID?
    var dressID: UUID?
    var shoesID: UUID?
    var outerwearID: UUID?
    var accessoryID: UUID?

    var isDressLook: Bool { dressID != nil }

    var allGarmentIDs: [UUID] {
        [topID, bottomID, dressID, shoesID, outerwearID, accessoryID].compactMap { $0 }
    }
}

struct SlotLocks: Equatable {
    var topLocked = false
    var bottomLocked = false
    var dressLocked = false

    var shoesLocked = false
    var layerLocked = false
    var finalLocked = false
}
