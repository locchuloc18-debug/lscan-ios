import SwiftUI
import VisionKit

/// Bọc trình quét tài liệu của Apple (VisionKit) — cùng engine với Notes.
/// Kèm bộ dịch/ẩn chữ tiếng Anh còn sót (ScannerLocalizer).
struct DocumentScanner: UIViewControllerRepresentable {
    let onFinish: ([UIImage]) -> Void
    let onCancel: () -> Void
    let onError: (Error) -> Void

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        context.coordinator.attach(controller)
        return controller
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        private let parent: DocumentScanner
        private weak var controller: VNDocumentCameraViewController?
        private var localizeTimer: Timer?

        init(_ parent: DocumentScanner) {
            self.parent = parent
        }

        func attach(_ controller: VNDocumentCameraViewController) {
            self.controller = controller
            localizeTimer?.invalidate()
            let timer = Timer(timeInterval: 0.15, repeats: true) { [weak self] _ in
                guard let self, let view = self.controller?.view else { return }
                ScannerLocalizer.apply(to: view)
            }
            RunLoop.main.add(timer, forMode: .common)
            localizeTimer = timer
        }

        private func stop() {
            localizeTimer?.invalidate()
            localizeTimer = nil
        }

        func documentCameraViewController(
            _ controller: VNDocumentCameraViewController,
            didFinishWith scan: VNDocumentCameraScan
        ) {
            stop()
            let images = (0..<scan.pageCount).map { scan.imageOfPage(at: $0) }
            parent.onFinish(images)
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            stop()
            parent.onCancel()
        }

        func documentCameraViewController(
            _ controller: VNDocumentCameraViewController,
            didFailWithError error: Error
        ) {
            stop()
            parent.onError(error)
        }

        deinit {
            localizeTimer?.invalidate()
        }
    }
}
