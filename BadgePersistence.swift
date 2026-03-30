//
//  BadgePersistence.swift
//  Moda
//
//  Created by Alexis on 2026/02/23.
//


import Foundation

enum BadgePersistence {
    private static let filename = "badges.json"

    static func load() -> BadgeStore {
        let url = fileURL()
        guard
            let data = try? Data(contentsOf: url),
            let store = try? JSONDecoder().decode(BadgeStore.self, from: data)
        else { return BadgeStore() }
        return store
    }

    static func save(_ store: BadgeStore) {
        let url = fileURL()
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted]
        guard let data = try? enc.encode(store) else { return }
        try? data.write(to: url, options: [.atomic])
    }

    private static func fileURL() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(filename)
    }
}