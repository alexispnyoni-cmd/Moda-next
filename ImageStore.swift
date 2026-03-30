import UIKit

enum ImageStore {

    // Folder where we store images
    private static var folderURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = docs.appendingPathComponent("ModaImages", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    /// Save a UIImage as PNG (keeps transparency) and return the filename
    static func save(_ image: UIImage) -> String {
        let filename = "\(UUID().uuidString).png"
        let url = folderURL.appendingPathComponent(filename)

        guard let data = image.pngData() else { return filename }

        do {
            try data.write(to: url, options: [.atomic])
        } catch {
            // fail silently to avoid crashing; you can print(error) if you want
        }

        return filename
    }

    /// Backwards compatibility for older calls like ImageStore.savePNG(...)
    static func savePNG(_ image: UIImage) -> String {
        save(image)
    }

    /// Load a saved image by filename
    static func load(_ filename: String) -> UIImage? {
        let url = folderURL.appendingPathComponent(filename)
        return UIImage(contentsOfFile: url.path)
    }

    /// Delete an image file (optional, but handy)
    static func delete(_ filename: String) {
        let url = folderURL.appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: url)
    }
}
