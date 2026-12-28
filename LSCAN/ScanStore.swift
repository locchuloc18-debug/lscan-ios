import Foundation
import UIKit

struct SavedScan: Identifiable, Equatable {
    let id: String
    let date: Date
    let pages: [UIImage]
}

enum ScanStoreError: LocalizedError {
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .encodingFailed:
            return "Không thể lưu bản scan."
        }
    }
}

/// Thư viện ảnh đã scan trong app (Documents/scans/<id>/0.jpg, 1.jpg… + meta.json).
enum ScanStore {
    static let directoryName = "scans"

    static var rootURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(directoryName, isDirectory: true)
    }

    @discardableResult
    static func save(_ pages: [UIImage]) throws -> SavedScan {
        let id = UUID().uuidString
        let dir = rootURL.appendingPathComponent(id, isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        for (index, image) in pages.enumerated() {
            guard let data = PhotoSaver.jpegData(from: image) else {
                throw ScanStoreError.encodingFailed
            }
            try data.write(to: dir.appendingPathComponent("\(index).jpg"), options: .atomic)
        }
        let now = Date()
        let meta: [String: Any] = ["date": now.timeIntervalSince1970, "count": pages.count]
        let metaData = try JSONSerialization.data(withJSONObject: meta)
        try metaData.write(to: dir.appendingPathComponent("meta.json"), options: .atomic)
        return SavedScan(id: id, date: now, pages: pages)
    }

    static func loadAll() -> [SavedScan] {
        guard let entries = try? FileManager.default.contentsOfDirectory(
            at: rootURL,
            includingPropertiesForKeys: [.isDirectoryKey]
        ) else {
            return []
        }
        var result: [SavedScan] = []
        for dir in entries {
            guard (try? dir.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true else { continue }
            let metaURL = dir.appendingPathComponent("meta.json")
            guard let metaData = try? Data(contentsOf: metaURL),
                  let meta = try? JSONSerialization.jsonObject(with: metaData) as? [String: Any],
                  let timestamp = meta["date"] as? Double,
                  let count = meta["count"] as? Int,
                  count > 0
            else { continue }

            var pages: [UIImage] = []
            for index in 0..<count {
                let url = dir.appendingPathComponent("\(index).jpg")
                if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                    pages.append(image)
                }
            }
            if pages.count == count {
                result.append(SavedScan(id: dir.lastPathComponent, date: Date(timeIntervalSince1970: timestamp), pages: pages))
            }
        }
        return result.sorted { $0.date > $1.date }
    }

    static func delete(_ scan: SavedScan) {
        try? FileManager.default.removeItem(at: rootURL.appendingPathComponent(scan.id, isDirectory: true))
    }
}
