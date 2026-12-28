import XCTest
@testable import LSCAN

final class ScannerLocalizerTests: XCTestCase {
    func testTranslatesScannerButtons() {
        XCTAssertEqual(ScannerLocalizer.replacement(for: "Retake"), "Chụp lại")
        XCTAssertEqual(ScannerLocalizer.replacement(for: "Keep Scan"), "Giữ ảnh")
        XCTAssertEqual(ScannerLocalizer.replacement(for: "Giữ bản quét"), "Giữ ảnh")
        XCTAssertNil(ScannerLocalizer.replacement(for: "LSCAN"))
    }

    func testHidesHintLabels() {
        XCTAssertTrue(ScannerLocalizer.shouldHide("Position the document in view"))
        XCTAssertTrue(ScannerLocalizer.shouldHide("Drag a corner to adjust"))
        XCTAssertTrue(ScannerLocalizer.shouldHide("Đặt tài liệu trong khung"))
        XCTAssertFalse(ScannerLocalizer.shouldHide("Giữ ảnh"))
    }
}
