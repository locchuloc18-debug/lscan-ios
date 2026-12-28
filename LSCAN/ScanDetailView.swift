import SwiftUI
import UIKit

/// Xem lại một bản scan đã lưu trong thư viện app.
struct ScanDetailView: View {
    let scan: SavedScan
    let onDelete: () -> Void
    let onClose: () -> Void

    @State private var pageIndex = 0
    @State private var showShare = false
    @State private var confirmDelete = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Xong") { onClose() }
                    .font(.headline)
                Spacer()
                Text("\(ScanDateFormat.string(from: scan.date)) · \(pageIndex + 1)/\(scan.pages.count)")
                    .font(.footnote.monospacedDigit())
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.bar)

            TabView(selection: $pageIndex) {
                ForEach(scan.pages.indices, id: \.self) { index in
                    Image(uiImage: scan.pages[index])
                        .resizable()
                        .scaledToFit()
                        .tag(index)
                        .padding(8)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .background(Color.black)

            HStack {
                Button {
                    showShare = true
                } label: {
                    Label("Gửi", systemImage: "paperplane.fill")
                        .font(.headline)
                        .frame(minWidth: 92)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.accentColor)
                .accessibilityLabel("Gửi")

                Spacer()

                Button(role: .destructive) {
                    confirmDelete = true
                } label: {
                    Image(systemName: "trash")
                        .font(.title2)
                        .frame(width: 56, height: 48)
                }
                .accessibilityLabel("Xoá")
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.bar)
        }
        .background(Color(.systemBackground))
        .sheet(isPresented: $showShare) {
            ShareSheet(items: scan.pages)
        }
        .alert("Xoá bản scan này?", isPresented: $confirmDelete) {
            Button("Xoá", role: .destructive) { onDelete() }
            Button("Huỷ", role: .cancel) {}
        } message: {
            Text("Ảnh đã lưu trong Thư viện Ảnh không bị xoá.")
        }
    }
}
