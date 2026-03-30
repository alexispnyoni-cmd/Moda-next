import Foundation

enum UserPhotoPersistence {
    private static let key = "userPhotoFilename"

    static func load() -> String? {
        UserDefaults.standard.string(forKey: key)
    }

    static func save(_ filename: String?) {
        if let filename {
            UserDefaults.standard.set(filename, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}
