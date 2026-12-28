# LSCAN — Thiết kế (2026-12-28)

## Mục tiêu
App iOS nội bộ quét tài liệu giống Notes: nhanh, ít bước, ảnh nét full-res.
Một luồng duy nhất: mở app → quét → xem lại → **Gửi** (Zalo bot) / **Lưu** (Photos) / **Xoá**. Không lên App Store.
Tên app: **LSCAN**. Biểu tượng: nền xanh lá, tối giản.

## Không làm (non-goals)
- Không PDF, không OCR trong app, không bộ lọc / chỉnh kích thước / cắt tay.
- Không lịch sử, không cài đặt, không iCloud, không push notification.
- Không chia sẻ cho máy người khác (chỉ 3 thiết bị của chủ tài khoản).

## Ràng buộc
- iPhone 8, iOS 16.7.16 → deployment target iOS 16.0; không dùng API iOS 26 (`RecognizeDocumentsRequest`).
- Không có Mac: build bằng GitHub Actions macOS runner; ký/cài bằng SideStore với Apple ID free (7 ngày, 3 app, 3 máy).
- PC Windows dùng cài SideStore lần đầu (iloader, cáp USB).
- VPS Linux đang chạy keno.id.vn: chỉ thêm mới, cô lập; không sửa gì của keno.id.vn.

## Kiến trúc

### App
- SwiftUI, bundle id `com.lscan.app`, tên hiển thị "LSCAN", icon nền xanh lá (#1FA855), accent color xanh lá.
- `DocumentScanner`: `UIViewControllerRepresentable` bọc `VNDocumentCameraViewController` (VisionKit).
  - Mở app → trình quét camera ngay (tự bắt mép, tự chụp, kéo phẳng, nhiều trang).
- Preview sau khi bấm "Xong" trong trình quét:
  - Xem các trang (paged scroll), không công cụ chỉnh sửa.
  - Thanh dưới: **Gửi** (trái) — **Xoá** (giữa, thùng rác) — **Lưu** (phải).
- **Lưu**: xin quyền Photos add-only (`PHPhotoLibrary.requestAuthorization(for: .addOnly)`), tạo/tìm album "Tài liệu quét", lưu từng trang dạng JPEG chất lượng 1.0 (full-res). Xong → thông báo ngắn → quay lại trình quét.
- **Gửi**: `UIActivityViewController` với ảnh JPEG full-res các trang → chọn Zalo → bot. (Ghi chú: Zalo có thể nén ảnh; nếu bot không đọc tốt thì đổi sang gửi file.)
- **Xoá**: bỏ bản quét hiện tại, quay lại trình quét.
- Không lưu trữ lâu dài trong app: ảnh chỉ nằm trong RAM/temp khi đang xem.
- `Info.plist`: `NSCameraUsageDescription`, `NSPhotoLibraryAddUsageDescription`.

### Build (GitHub Actions)
- `.github/workflows/ios.yml` trên `macos-latest`:
  - `xcodebuild test` trên simulator (unit test nhỏ cho PhotoSaver).
  - `xcodebuild -project ... -scheme ... -sdk iphoneos -configuration Release CODE_SIGNING_ALLOWED=NO`
  - Đóng gói `Payload/` → `LSCAN.ipa` → upload artifact.
  - Bước tuỳ chọn: scp lên VPS + cập nhật `source.json` (khi có secret SSH).

### VPS (thêm mới, cô lập)
- Docker `dadoum/anisette-v3-server` nghe `127.0.0.1:6969`, volume riêng.
- File nginx mới cho subdomain mới (vd `ani.<domain>`):
  - `/` → proxy `127.0.0.1:6969` (có WebSocket)
  - `/scan/` → thư mục tĩnh chứa `LSCAN.ipa` + `source.json` + `icon.png`
  - Cert Let's Encrypt riêng cho subdomain.
- Không sửa vhost/container/DB của keno.id.vn.
- Rollback: xoá file nginx mới + cert + container + thư mục tĩnh.

### iPhone (SideStore)
1. Cài SideStore 1 lần bằng iloader (PC Windows, cáp USB).
2. Đăng nhập Apple ID (phụ khuyến nghị) trong SideStore.
3. Thêm Source `https://<subdomain>/scan/source.json` → cài app.
4. WireGuard Loopback (hoặc LocalDevVPN nếu đã có) + Background App Refresh + Shortcuts automation (cắm sạc + Wi-Fi → refresh) → tự ký lại mỗi 7 ngày, giữ dữ liệu.

## Kiểm thử / nghiệm thu
- CI build xanh; cài được qua SideStore; mở app vào camera ngay.
- Quét 1 & nhiều trang; **Lưu** → ảnh xuất hiện trong album "Tài liệu quét"; **Gửi** → share sheet Zalo với ảnh; **Xoá** → quay lại camera; không crash.
- Dữ liệu còn nguyên sau khi SideStore refresh (cùng bundle id).
- Không có Simulator/Mac: test thật trên iPhone 8 do chủ máy thao tác; lỗi gửi ảnh chụp màn hình/log.

## Việc còn lại (chủ máy quyết)
- Subdomain dùng cho anisette/IPA (nên tách khỏi keno.id.vn nếu có domain khác).
- Dùng Apple ID chính hay tạo Apple ID phụ.
- Quyền truy cập VPS (SSH) + GitHub repo để đẩy code.

## v2 (2026-12-29) — giữ VisionKit, bổ sung UI
- App khai báo tiếng Việt (`CFBundleDevelopmentRegion=vi`, `CFBundleLocalizations=[vi]`, `CFBundleAllowMixedLocalizations`) để trình quét VisionKit hiển thị tiếng Việt; kèm `ScannerLocalizer` dịch/ẩn các chữ Anh còn sót (Retake → Chụp lại, Keep Scan/Giữ bản quét → Giữ ảnh, ẩn "Position the document in view", "Drag a corner…").
- Mở app → Trang chủ: nút lớn "Quét tài liệu" giữa màn hình + Thư viện ảnh đã scan (lưới thumbnail, bấm xem lại, Gửi/Xoá trong chi tiết). Không tự mở camera.
- Lưu: lưu ảnh vào Photos album "Tài liệu quét" + lưu bản scan vào thư viện app (`ScanStore`, Documents/scans), không đóng/không reset màn hình, hiện "Đã lưu N trang", nút chuyển "Đã lưu".
- Preview có nút "Xong" (về trang chủ); thùng rác bỏ bản quét hiện tại.
- Không làm (vẫn cần camera tự làm nếu muốn): flash mặc định tắt, thanh nút trên crop/bộ lọc/xoay, khung nhận diện live.
