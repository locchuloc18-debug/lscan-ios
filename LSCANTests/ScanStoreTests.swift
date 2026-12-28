import XCTest
import UIKit
@testable import LSCAN

final class ScanStoreTests: XCTestCase {
    private var createdIDs: [String] = []

    override func tearDown() {
        for scan in ScanStore.loadAll() where createdIDs.contains(scan.id) {
            ScanStore.delete(scan)
        }
        createdIDs = []
        super.tearDown()
    }

    private func makeImage(color: UIColor) -> UIImage {
        let size = CGSize(width: 300, height: 400)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }

    func testSaveLoadDelete() throws {
        let scan = try ScanStore.save([makeImage(color: .systemGreen), makeImage(color: .white)])
        createdIDs.append(scan.id)

        let loaded = ScanStore.loadAll()
        let found = try XCTUnwrap(loaded.first { $0.id == scan.id })
        XCTAssertEqual(found.pages.count, 2)
        XCTAssertEqual(found.pages[0].size.width, 300, accuracy: 1)
        XCTAssertEqual(loaded.first?.id, scan.id)

        ScanStore.delete(scan)
        XCTAssertFalse(ScanStore.loadAll().contains { $0.id == scan.id })
    }
}
