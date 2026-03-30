//
//  TryOnPhotoStore.swift
//  Moda
//
//  Created by Alexis on 2026/03/03.
//


import Foundation
import UIKit

enum TryOnPhotoStore {

    /// Save a user photo as JPEG in Documents and return the filename
    static func save(image: UIImage) throws -> String {
        let filename = "tryon_user_\(UUID().uuidString).jpg"
        let url = documentsDirectory().appendingPathComponent(filename)

        guard let data = image.jpegData(compressionQuality: 0.92) else {
            throw NSError(domain: "TryOnPhotoStore", code: 1, userInfo: [NSLocalizedDescriptionKey: "Could not encode JPEG"])
        }

        try data.write(to: url, options: [.atomic])
        return filename
    }

    /// Load a user photo by filename
    static func load(filename: String) -> UIImage? {
        guard !filename.isEmpty else { return nil }
        let url = documentsDirectory().appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    /// Delete a stored photo by filename
    static func delete(filename: String) {
        guard !filename.isEmpty else { return }
        let url = documentsDirectory().appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: url)
    }

    private static func documentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}