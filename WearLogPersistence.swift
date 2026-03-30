import Foundation

enum WearLogPersistence {
    private static let filename = "wearlog.json"

    static func load() -> WearLog {
        let url = fileURL()
        guard
            let data = try? Data(contentsOf: url),
            let log = try? JSONDecoder().decode(WearLog.self, from: data)
        else {
            return WearLog()
        }
        return log
    }

    static func save(_ log: WearLog) {
        let url = fileURL()
        let enc = JSONEncoder()
        enc.outputFormatting = [.prettyPrinted]
        guard let data = try? enc.encode(log) else { return }
        try? data.write(to: url, options: [.atomic])
    }

    private static func fileURL() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(filename)
    }
}
