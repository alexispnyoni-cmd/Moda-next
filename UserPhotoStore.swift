//
//  UserPhotoStore.swift
//  Moda
//
//  Created by Alexis on 2026/02/28.
//
import Foundation
import UIKit

enum UserPhotoStore {

    static func saveImageToDocuments(_ image: UIImage) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.92) else { return nil }

        let filename = "user_tryon_\(UUID().uuidString).jpg"
        let url = documentsURL().appendingPathComponent(filename)

        do {
            try data.write(to: url, options: .atomic)
            return filename
        } catch {
            print("Failed to save user image:", error)
            return nil
        }
    }

    static func loadImageFromDocuments(filename: String) -> UIImage? {
        let url = documentsURL().appendingPathComponent(filename)
        return UIImage(contentsOfFile: url.path)
    }

    static func deleteFromDocuments(filename: String) {
        let url = documentsURL().appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: url)
    }

    private static func documentsURL() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
