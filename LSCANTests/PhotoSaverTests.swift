import XCTest
import UIKit
@testable import LSCAN

final class PhotoSaverTests: XCTestCase {
    func testJPEGDataKeepsFullResolution() throws {
        let size = CGSize(width: 1200, height: 1600)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let image = renderer.image { context in
            UIColor.systemGreen.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor.white.setFill()
            context.fill(CGRect(x: 100, y: 100, width: 600, height: 40))
        }

        let data = try XCTUnwrap(PhotoSaver.jpegData(from: image))
        XCTAssertGreaterThan(data.count, 5_000)

        let decoded = try XCTUnwrap(UIImage(data: data))
        XCTAssertEqual(decoded.size.width, size.width, accuracy: 1)
        XCTAssertEqual(decoded.size.height, size.height, accuracy: 1)
    }

    func testAlbumName() {
        XCTAssertEqual(PhotoSaver.albumName, "Tài liệu quét")
    }

    func testInfoPlistHasPhotoLibraryUsageDescriptions() {
        let read = Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryUsageDescription") as? String
        let add = Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryAddUsageDescription") as? String
        XCTAssertFalse((read ?? "").isEmpty)
        XCTAssertFalse((add ?? "").isEmpty)
    }
}
