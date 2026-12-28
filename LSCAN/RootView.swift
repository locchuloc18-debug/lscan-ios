import SwiftUI
import UIKit
import VisionKit

struct RootView: View {
    @State private var pages: [UIImage] = []
    @State private var showScanner = false
    @State private var scannerError: String?
    @State private var scans: [SavedScan] = []
    @State private var selectedScan: SavedScan?

    var body: some View {
        ZStack {
            if pages.isEmpty {
                HomeView(
                    scans: scans,
                    scannerError: scannerError,
                    onScan: openScanner,
                    onSelect: { selectedScan = $0 }
                )
            } else {
                PreviewView(
                    pages: pages,
                    onSaved: { scans = ScanStore.loadAll() },
                    onDelete: { pages = [] },
                    onClose: { pages = [] }
                )
            }
        }
        .fullScreenCover(isPresented: $showScanner) {
            DocumentScanner(
                onFinish: { scanned in
                    scannerError = nil
                    pages = scanned
                    showScanner = false
                },
                onCancel: { showScanner = false },
                onError: { error in
                    scannerError = error.localizedDescription
                    showScanner = false
                }
            )
            .ignoresSafeArea()
        }
        .sheet(item: $selectedScan) { scan in
            ScanDetailView(
                scan: scan,
                onDelete: {
                    ScanStore.delete(scan)
                    scans = ScanStore.loadAll()
                    selectedScan = nil
                },
                onClose: { selectedScan = nil }
            )
        }
        .onAppear {
            scans = ScanStore.loadAll()
        }
    }

    private func openScanner() {
        guard VNDocumentCameraViewController.isSupported else {
            scannerError = "Máy này không hỗ trợ quét tài liệu bằng camera."
            return
        }
        scannerError = nil
        showScanner = true
    }
}
