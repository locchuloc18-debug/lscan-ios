import UIKit

/// Dịch/ẩn các chữ tiếng Anh còn sót của trình quét VisionKit (chỉ dùng nội bộ, không lên App Store).
/// Nếu iOS đã hiển thị tiếng Việt theo ngôn ngữ app thì không tìm thấy chữ Anh nào → không làm gì.
enum ScannerLocalizer {
    static let replacements: [String: String] = [
        "Retake": "Chụp lại",
        "Keep Scan": "Giữ ảnh",
        "Keep": "Giữ ảnh",
        "Giữ bản quét": "Giữ ảnh",
        "Cancel": "Huỷ",
        "Done": "Xong",
        "Save": "Lưu",
        "Auto": "Tự động",
        "Manual": "Thủ công",
        "Take Picture": "Chụp",
        "Capture": "Chụp",
        "Flash": "Đèn flash",
        "On": "Bật",
        "Off": "Tắt",
        "Filters": "Bộ lọc",
        "Filter": "Bộ lọc",
        "Original": "Gốc",
        "Color": "Màu",
        "Grayscale": "Xám",
        "Black & White": "Đen trắng",
        "Photo": "Ảnh",
        "Crop": "Cắt",
        "Rotate": "Xoay",
        "Delete": "Xoá",
        "Adjust": "Điều chỉnh",
        "Edit": "Sửa",
        "Scan": "Quét",
        "Scan Document": "Quét tài liệu",
        "Scan Documents": "Quét tài liệu",
        "Auto Capture": "Tự động chụp",
        "Multiple Pages": "Nhiều trang",
        "Single Page": "Một trang",
    ]

    static let hiddenExact: Set<String> = [
        "Position the document in view",
        "Drag a corner to adjust",
        "Drag a corner to adjust the scan",
        "Drag a corner to adjust the scan area",
    ]

    static let hiddenPrefixes: [String] = [
        "Position the document",
        "Drag a corner",
        "Đặt tài liệu",
        "Kéo góc",
    ]

    static func replacement(for text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return replacements[trimmed]
    }

    static func shouldHide(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if hiddenExact.contains(trimmed) { return true }
        return hiddenPrefixes.contains { trimmed.hasPrefix($0) }
    }

    static func apply(to root: UIView) {
        if let label = root as? UILabel, let text = label.text {
            if let mapped = replacement(for: text) {
                if label.text != mapped { label.text = mapped }
            } else if shouldHide(text) {
                if !label.isHidden { label.isHidden = true }
            }
        }
        if let button = root as? UIButton {
            if let title = button.title(for: .normal) {
                if let mapped = replacement(for: title) {
                    if button.title(for: .normal) != mapped {
                        button.setTitle(mapped, for: .normal)
                    }
                } else if shouldHide(title) {
                    if !button.isHidden { button.isHidden = true }
                }
            }
        }
        for subview in root.subviews {
            apply(to: subview)
        }
    }
}
