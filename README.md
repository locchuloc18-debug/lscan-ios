# LSCAN

App iOS nội bộ quét tài liệu: mở app → quét (VisionKit, cùng engine với Notes) → **Gửi** (Zalo) / **Lưu** (Photos, album "Tài liệu quét") / **Xoá**. Không PDF, không OCR, không bộ lọc, không lịch sử.

- Bundle id: `com.lscan.app` · iOS 16.0+ · iPhone
- Spec: `docs/superpowers/specs/2026-12-28-lscan-design.md`
- Plan: `docs/superpowers/plans/2026-12-28-lscan.md`

## Cấu trúc

```
LSCAN/            mã nguồn SwiftUI (RootView, DocumentScanner, PreviewView, PhotoSaver, ShareSheet)
LSCANTests/       unit test (PhotoSaver)
scripts/          make_icon.py (icon xanh lá), make_source.py (source.json cho SideStore)
deploy/           vps_setup.sh, rollback.sh (chỉ thêm mới, cô lập, không đụng site khác)
.github/workflows/ios.yml   test + build unsigned IPA + upload artifact (+ deploy VPS nếu có secret)
project.yml       XcodeGen (không cần mở Xcode trên máy)
```

## Build

Mỗi lần push lên `main`, GitHub Actions (macOS runner) sẽ:
1. `xcodegen generate`
2. `xcodebuild test` trên simulator
3. `xcodebuild` bản Release `iphoneos` không ký → đóng gói `LSCAN.ipa` → artifact `LSCAN-ipa`

Tải IPA: tab Actions → run mới nhất → Artifacts → `LSCAN-ipa`.

## VPS (một lần, chỉ thêm mới)

Yêu cầu: VPS Linux có nginx + docker + certbot, đã trỏ DNS subdomain mới (vd `ani.tenmien.com`) về IP VPS.

```bash
sudo bash deploy/vps_setup.sh ani.tenmien.com you@email.com
```

Thêm mới, không sửa gì đang có:
- container `anisette-v3` nghe `127.0.0.1:6969`, volume `anisette-v3_data`
- `/etc/nginx/sites-available/lscan-<subdomain>` + symlink trong `sites-enabled` (`/` → anisette, `/scan/` → `/var/www/lscan/scan/`)
- cert Let's Encrypt riêng cho subdomain
- `/var/www/lscan/scan/servers.json`

Rollback: `sudo bash deploy/rollback.sh ani.tenmien.com`

### GitHub secrets cho bước deploy

| Loại | Tên | Giá trị |
|---|---|---|
| Secret | `VPS_HOST` | IP hoặc host VPS |
| Secret | `VPS_USER` | user SSH (cần quyền ghi `/var/www/lscan`) |
| Secret | `VPS_SSH_KEY` | private key SSH (nên tạo key riêng, giới hạn quyền) |
| Secret | `VPS_PORT` | tuỳ chọn, mặc định 22 |
| Variable | `PUBLIC_BASE_URL` | `https://ani.tenmien.com/scan` |

Chưa cấu hình secrets thì workflow vẫn build IPA, chỉ bỏ qua bước deploy.

## iPhone (làm một lần)

1. Cài **SideStore** lên iPhone bằng **iloader** trên PC Windows (cáp USB): tải iloader, đăng nhập Apple ID (nên tạo Apple ID phụ free, bật 2FA), chọn iPhone → Install SideStore.
2. Trên iPhone: Settings → Privacy & Security → **Developer Mode** → bật, khởi động lại; tin cậy chứng chỉ trong Settings → General → VPN & Device Management.
3. Cài **WireGuard** (App Store, free) + thêm tunnel Loopback (SideStore 0.7.0+: Settings → User Customizations → Export WireGuard Config → mở bằng WireGuard → bật EMProxy (WireGuard) Server). Nếu máy đã có LocalDevVPN từ trước thì dùng cái đó.
4. Trong SideStore: Settings → Anisette Servers → dán `https://ani.tenmien.com/scan/servers.json` → Refresh Servers → chọn `lscan`.
5. SideStore → Sources → thêm `https://ani.tenmien.com/scan/source.json` → cài **LSCAN**.
6. Bật Background App Refresh cho SideStore. Tạo Shortcuts automation (cắm sạc + Wi-Fi → bật WireGuard tunnel → mở SideStore refresh) để chắc ăn.
7. Quyền của LSCAN: Camera (quét), Thêm ảnh (lưu vào album "Tài liệu quét").
