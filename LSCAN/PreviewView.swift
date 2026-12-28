import SwiftUI
import UIKit

struct PreviewView: View {
    let pages: [UIImage]
    let onSaved: () -> Void
    let onDelete: () -> Void
    let onClose: () -> Void

    @State private var pageIndex = 0
    @State private var isSaving = false
    @State private var saved = false
    @State private var toast: String?
    @State private var saveError: String?
    @State private var showShare = false

    var body: some View {
        VStack(spacing: 0) {
            topBar
            TabView(selection: $pageIndex) {
                ForEach(pages.indices, id: \.self) { index in
                    Image(uiImage: pages[index])
                        .resizable()
                        .scaledToFit()
                        .tag(index)
                        .padding(8)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .background(Color.black)
            bottomBar
        }
        .background(Color(.systemBackground))
        .overlay(alignment: .top) {
            if let toast {
                Text(toast)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.accentColor, in: Capsule())
                    .padding(.top, 56)
            }
        }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: pages)
        }
        .alert("Lưu thất bại", isPresented: Binding(
            get: { saveError != nil },
            set: { if !$0 { saveError = nil } }
        )) {
            Button("OK", role: .cancel) { saveError = nil }
        } message: {
            Text(saveError ?? "")
        }
    }

    private var topBar: some View {
        HStack {
            Button("Xong") { onClose() }
                .font(.headline)
                .disabled(isSaving)
            Spacer()
            if pages.count > 1 {
                Text("\(pageIndex + 1)/\(pages.count)")
                    .font(.footnote.monospacedDigit())
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.bar)
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            Button {
                showShare = true
            } label: {
                Label("Gửi", systemImage: "paperplane.fill")
                    .font(.headline)
                    .frame(minWidth: 92)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.accentColor)
            .disabled(isSaving)
            .accessibilityLabel("Gửi")

            Spacer()

            Button(role: .destructive) {
                onDelete()
            } label: {
                Image(systemName: "trash")
                    .font(.title2)
                    .frame(width: 56, height: 48)
            }
            .disabled(isSaving)
            .accessibilityLabel("Xoá")

            Spacer()

            Button {
                save()
            } label: {
                Group {
                    if isSaving {
                        ProgressView()
                            .frame(minWidth: 92)
                    } else if saved {
                        Label("Đã lưu", systemImage: "checkmark")
                            .font(.headline)
                            .frame(minWidth: 92)
                    } else {
                        Label("Lưu", systemImage: "square.and.arrow.down.fill")
                            .font(.headline)
                            .frame(minWidth: 92)
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.accentColor)
            .disabled(isSaving || saved)
            .accessibilityLabel("Lưu")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.bar)
    }

    private func save() {
        guard !isSaving, !saved else { return }
        isSaving = true
        let images = pages
        Task {
            do {
                try await PhotoSaver.save(images)
                _ = try ScanStore.save(images)
                await MainActor.run {
                    isSaving = false
                    saved = true
                    toast = "Đã lưu \(images.count) trang"
                    onSaved()
                }
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                await MainActor.run { toast = nil }
            } catch {
                await MainActor.run {
                    isSaving = false
                    saveError = error.localizedDescription
                }
            }
        }
    }
}
