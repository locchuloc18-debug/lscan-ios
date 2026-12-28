import SwiftUI
import UIKit

struct HomeView: View {
    let scans: [SavedScan]
    let scannerError: String?
    let onScan: () -> Void
    let onSelect: (SavedScan) -> Void

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text("LSCAN")
                    .font(.system(size: 34, weight: .heavy))
                    .foregroundColor(.accentColor)
                    .padding(.top, 16)

                if let scannerError {
                    Text(scannerError)
                        .font(.footnote)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.top, 8)
                }

                Button(action: onScan) {
                    VStack(spacing: 14) {
                        Image(systemName: "doc.viewfinder")
                            .font(.system(size: 64, weight: .regular))
                        Text("Quét tài liệu")
                            .font(.title.bold())
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .foregroundColor(.white)
                    .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Quét tài liệu")
                .padding(.horizontal, 20)
                .padding(.top, 28)

                HStack {
                    Text("Thư viện ảnh đã scan")
                        .font(.headline)
                    Spacer()
                    if !scans.isEmpty {
                        Text("\(scans.count)")
                            .font(.subheadline.monospacedDigit())
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 28)
                .padding(.bottom, 10)

                if scans.isEmpty {
                    Text("Chưa có ảnh nào. Bấm “Quét tài liệu” để bắt đầu.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.top, 24)
                } else {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(scans) { scan in
                            Button {
                                onSelect(scan)
                            } label: {
                                ScanThumbnail(scan: scan)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(Color(.systemBackground))
    }
}

private struct ScanThumbnail: View {
    let scan: SavedScan

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if let first = scan.pages.first {
                Image(uiImage: first)
                    .resizable()
                    .scaledToFill()
                    .frame(minWidth: 0, maxWidth: .infinity)
                    .frame(height: 130)
                    .clipped()
            } else {
                Color(.secondarySystemBackground)
                    .frame(height: 130)
            }
            if scan.pages.count > 1 {
                Text("\(scan.pages.count)")
                    .font(.caption2.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color.black.opacity(0.65), in: Capsule())
                    .padding(6)
            }
        }
        .frame(height: 130)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(alignment: .bottomLeading) {
            Text(ScanDateFormat.string(from: scan.date))
                .font(.caption2)
                .foregroundColor(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Color.black.opacity(0.45), in: Capsule())
                .padding(6)
        }
    }
}

enum ScanDateFormat {
    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "vi_VN")
        f.dateFormat = "dd/MM HH:mm"
        return f
    }()

    static func string(from date: Date) -> String {
        formatter.string(from: date)
    }
}
