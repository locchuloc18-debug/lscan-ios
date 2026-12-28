import SwiftUI
import UIKit
import VisionKit

struct RootView: View {
    @State private var pages: [UIImage] = []
    @State private var showScanner = false
    @State private var scannerError: String?

    var body: some View {
        ZStack {
            if pages.isEmpty {
                launchView
            } else {
                PreviewView(pages: pages, onSaved: reset, onDelete: reset)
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
        .onAppear {
            if pages.isEmpty {
                openScannerIfNeeded()
            }
        }
    }

    private var launchView: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.viewfinder")
                .font(.system(size: 72, weight: .regular))
                .foregroundColor(.accentColor)
            Text("LSCAN")
                .font(.largeTitle.bold())
            if let scannerError {
                Text(scannerError)
                    .font(.footnote)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            Button {
                openScannerIfNeeded()
            } label: {
                Label("Quét tài liệu", systemImage: "camera.viewfinder")
                    .font(.headline)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private func openScannerIfNeeded() {
        guard VNDocumentCameraViewController.isSupported else {
            scannerError = "Máy này không hỗ trợ quét tài liệu bằng camera."
            return
        }
        showScanner = true
    }

    private func reset() {
        pages = []
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            openScannerIfNeeded()
        }
    }
}
