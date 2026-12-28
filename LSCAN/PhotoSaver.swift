import Photos
import UIKit

enum PhotoSaverError: LocalizedError {
    case notAuthorized
    case encodingFailed
    case albumFailed

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Chưa được phép thêm ảnh. Hãy bật trong Cài đặt > LSCAN > Ảnh."
        case .encodingFailed:
            return "Không thể mã hoá ảnh."
        case .albumFailed:
            return "Không thể tạo album Tài liệu quét."
        }
    }
}

/// Lưu các trang quét vào Thư viện Ảnh (album "Tài liệu quét") dạng JPEG full-res.
enum PhotoSaver {
    static let albumName = "Tài liệu quét"

    static func jpegData(from image: UIImage) -> Data? {
        image.jpegData(compressionQuality: 1.0)
    }

    static func save(_ images: [UIImage]) async throws {
        guard !images.isEmpty else { return }

        // Tạo album cần quyền đọc-ghi (readWrite); thiếu key NSPhotoLibraryUsageDescription sẽ crash TCC.
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        guard status == .authorized || status == .limited else {
            throw PhotoSaverError.notAuthorized
        }

        let datas = images.compactMap(jpegData(from:))
        guard datas.count == images.count else {
            throw PhotoSaverError.encodingFailed
        }

        if status == .limited {
            // Người dùng chọn "Limited Access": không tạo được album, lưu thẳng vào Thư viện Ảnh.
            try await performChanges {
                for data in datas {
                    let request = PHAssetCreationRequest.forAsset()
                    request.addResource(with: .photo, data: data, options: nil)
                }
            }
            return
        }

        let album = try await findOrCreateAlbum(named: albumName)

        var identifiers: [String] = []
        try await performChanges {
            for data in datas {
                let request = PHAssetCreationRequest.forAsset()
                request.addResource(with: .photo, data: data, options: nil)
                if let placeholder = request.placeholderForCreatedAsset {
                    identifiers.append(placeholder.localIdentifier)
                }
            }
        }

        let assets = PHAsset.fetchAssets(withLocalIdentifiers: identifiers, options: nil)
        guard assets.count > 0 else { return }
        try await performChanges {
            PHAssetCollectionChangeRequest(for: album)?.addAssets(assets)
        }
    }

    private static func findOrCreateAlbum(named name: String) async throws -> PHAssetCollection {
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "localizedTitle == %@", name)
        let existing = PHAssetCollection.fetchAssetCollections(
            with: .album,
            subtype: .albumRegular,
            options: options
        )
        if let album = existing.firstObject {
            return album
        }

        var placeholder: PHObjectPlaceholder?
        try await performChanges {
            let request = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: name)
            placeholder = request.placeholderForCreatedAssetCollection
        }

        guard let identifier = placeholder?.localIdentifier,
              let album = PHAssetCollection.fetchAssetCollections(
                withLocalIdentifiers: [identifier],
                options: nil
              ).firstObject
        else {
            throw PhotoSaverError.albumFailed
        }
        return album
    }

    private static func performChanges(_ block: @escaping () -> Void) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHPhotoLibrary.shared().performChanges(block) { success, error in
                if success {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: error ?? PhotoSaverError.albumFailed)
                }
            }
        }
    }
}
