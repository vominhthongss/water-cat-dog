# Lịch sử Thay đổi (Changelog) — CS Cat Dog

Mọi thay đổi đáng chú ý của **CS Cat Dog // Tactical Bot FPS** được ghi nhận tại đây.  
Định dạng tuân theo [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) và [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

> **Ngôn ngữ**: [English](../../en/05-operations-history/changelog.md) | Tiếng Việt

---

## [1.0.0] — 2026-11-29

### Đã thêm mới (Added)
- **6 Bản đồ 3D thuộc 2 Chế độ chơi** (`MapData.gd`, `ArenaBuilder.gd`):
  - *Đặt Bom (Bomb Defusal)*: Khu Sa Mạc (Dust Sector), Cảng Container (Cargo Dock), Thành Cổ (Old Citadel) — đủ Site A & B, cơ chế đặt/gỡ/nổ C4, xung Ra-đa và tiếng bíp tăng dần.
  - *Đấu Đội (Team Battle)*: Tiền Đồn Tuyết (Snow Outpost), Nhà Kho CQB (Killhouse Warehouse), Lọc Dầu Đêm (Night Refinery).
- **2 Phe chơi được & Quy mô lên tới 10v10**:
  - **Chó Cảnh Sát (`CT`)** và **Mèo Ăn Cướp (`T`)** với tai đặc trưng từng loài, khớp gối/giày/đuôi chuyển động mượt, bàn tay 5 ngón, viewmodel đồng bộ theo phe và bóng nhân vật `SHADOWS_ONLY`.
  - Hỗ trợ đội hình cân bằng tối đa `10v10` (19 Bot hoạt động song song).
- **Chiến đấu & Kho 10 Vũ khí**:
  - `AK-47`, `M4A1-S`, `AWP`, `P90`, `Nova`, `Desert Eagle`, `USP-S`, `Karambit`, `HE Grenade`, `Flashbang`.
  - Hệ thống đạn đạo theo vùng trúng, suy giảm cự ly, bắn xuyên vật cản, hấp thụ giáp/mũ, mẫu độ giật và độ tản đạn động.
  - Thời gian rút súng, hoạt ảnh nhấc/lên đạn và chu trình bắn AWP (tự thoát ống ngắm → kéo chốt → tự mở lại ống ngắm).
  - Lựu đạn giữ gồng lực (`0.90s`) nội suy vận tốc, góc nâng và thời gian nổ, hỗ trợ hủy gồng an toàn.
  - Bot chết rơi súng 3D kèm đạn cho phép nhặt/đổi (`E` / nút cảm ứng) và dọn xác sạch sau `0.25s`.
- **Vòng lặp Hiệp đấu, Chuỗi Hạ gục & Âm thanh**:
  - Đếm ngược đóng băng đầu hiệp `3.0s` chỉ hiện số (`3 → 2 → 1 → LET'S GO!`), cho phép xoay camera trước khi xuất phát.
  - Chế độ Quan sát đồng minh khi bị hạ kèm thao tác `[SPACE]` / `QUA HIỆP`.
  - Biểu tượng ngôi sao 5 cánh `KillBadgeControl` (mạng 1 im lặng; `DOUBLE KILL` → `UNSTOPPABLE` trong cửa sổ `6.0s`).
  - `TacticalAudioManager` tổng hợp 22 WAV SFX thủ tục trong bộ nhớ + 12 giọng đọc thông báo theo phe CT/T (`assets/audio/voices/`).
- **Điều khiển Đa nền tảng & Tùy biến**:
  - Desktop Pointer Lock, xoay camera bằng phím mũi tên và tương thích `Ctrl + Click` trên macOS.
  - `TouchControls` đa điểm tách vùng trái/phải, tính delta từng ngón tay, chặn chuột giả lập di động, và **Trình tùy chỉnh bố cục Joycon trước trận (chỉ Mobile/Touch)** cho phép kéo vị trí, chỉnh cỡ (`0.60–1.60×`), chỉnh độ mờ (`0.25–1.00`) lưu vào `user://settings.cfg`.
  - Tùy chỉnh Độ nhạy Camera (`0.25–3.00`) và Nghịch đảo chuột X/Y ở cả Cài đặt và Pause.
  - Giao diện song ngữ **Tiếng Việt (`vi`)** & **Tiếng Anh (`en`)** góc vuông `0px`, tự động căn lề Safe Area (Dynamic Island & Home Indicator).
- **Quảng cáo, Tài nguyên Store & Sẵn sàng Phát hành**:
  - Lớp bọc Google AdMob nạp động (`scripts/autoload/ad_manager.gd`, Poing Studios `v5.1.0`) tích hợp UMP/GDPR, khai báo ATT, Rewarded `+$1,500` tại Kho Vũ Khí & Game Over, và Interstitial có kiểm soát tại Game Over (đã loại bỏ hoàn toàn Banner).
  - Preset xuất bản cho **Web** (tương thích static host, không threads), **Android** (`.aab`, API 24–36) và **iOS** (`.ipa`, iOS 15.0+, `PrivacyInfo.xcprivacy`).
  - Công cụ headless bake toàn bộ bộ icon & banner (`tools/bake_store_icons.gd`) cùng mẫu mô tả Store / Chính sách bảo mật (`store/`).
- **Kiểm thử Tự động**:
  - Mở rộng bộ test headless (`tests/run_tests.gd`) lên **344 assertions** bao phủ luật chơi, vật lý, logic bot, UI, cảm ứng, Safe Area, 6 bản đồ, Đặt Bom, chuỗi hạ gục, Joycon Editor và tài nguyên phát hành.

### Đã sửa lỗi (Fixed)
- Triệt tiêu độ trễ 1 frame khi vẩy tâm và lỗi lệch giật trước phát bắn đầu của AWP khi đang mở ống ngắm đứng yên.
- Sửa triệt để lỗi tự động bắn kẹt cò khi người chơi chết lúc đang giữ chuột bắn rồi bấm `QUA HIỆP` sang hiệp mới.
- Loại bỏ ký tự Unicode `▶` (U+25B6) bị lỗi font khỏi nút Bắt đầu trận đấu.
- Khắc phục rác bộ nhớ `StyleBoxFlat` / Killfeed ở HUD, cấp phát heap trong `intersect_segment_aabb` và rò rỉ mảng listener trong `AdManagerNode`.
- Tự động tạm dừng trận đấu khi app di động bị ẩn/mất tiêu điểm nhưng vẫn giữ nguyên trạng thái Kho Vũ Khí khi quay lại từ quảng cáo Rewarded.
