import SwiftUI
import UIKit

struct PreviewView: View {
    let pages: [UIImage]
    let onSaved: () -> Void
    let onDelete: () -> Void

    @State private var pageIndex = 0
    @State private var isSaving = false
    @State private var toast: String?
    @State private var saveError: String?
    @State private var showShare = false

    var body: some View {
        VStack(spacing: 0) {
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
            .overlay(alignment: .top) {
                if pages.count > 1 {
                    Text("\(pageIndex + 1)/\(pages.count)")
                        .font(.footnote.monospacedDigit())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.top, 10)
                }
            }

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
                    .padding(.top, 12)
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
                    } else {
                        Label("Lưu", systemImage: "square.and.arrow.down.fill")
                            .font(.headline)
                            .frame(minWidth: 92)
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.accentColor)
            .disabled(isSaving)
            .accessibilityLabel("Lưu")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.bar)
    }

    private func save() {
        guard !isSaving else { return }
        isSaving = true
        let images = pages
        Task {
            do {
                try await PhotoSaver.save(images)
                await MainActor.run {
                    isSaving = false
                    toast = "Đã lưu \(images.count) trang"
                }
                try? await Task.sleep(nanoseconds: 900_000_000)
                await MainActor.run {
                    onSaved()
                }
            } catch {
                await MainActor.run {
                    isSaving = false
                    saveError = error.localizedDescription
                }
            }
        }
    }
}
