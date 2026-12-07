# Hướng dẫn Lập trình viên (Developer Guide) — CS Cat Dog

> **Phương pháp**: Diátaxis (Hướng dẫn cài đặt & Tác vụ kỹ thuật)  
> **Engine**: Godot 4.7.2 (`GL Compatibility`)  
> **Ngôn ngữ**: [English](../../en/03-guides/developer-guide.md) | Tiếng Việt

---

## 1. Yêu cầu Môi trường & Khởi chạy Dự án

### Công cụ cần thiết

- **Godot Engine 4.7.2** (bản chuẩn GDScript; không cần `.NET`)
- **Git**
- Tùy chọn (khi đóng gói phát hành):
  - **Android**: JDK 17, Android SDK (API 24–36), Godot 4.7.2 Export Templates, `adb`
  - **iOS**: macOS có Xcode 26+ / iOS 26 SDK, Apple Developer Team ID
  - **Kiểm thử Web cục bộ**: Python 3 (`python3 -m http.server`)

### Mở và chạy dự án

1. Clone repository và mở `project.godot` bằng Godot 4.7.2.
2. Kiểm tra **Project → Project Settings → Autoload** đã đăng ký đủ:
   - `TacticalAudio` → `res://scripts/audio/TacticalAudio.gd`
   - `AdManager` → `res://scripts/autoload/ad_manager.gd`
3. Nhấn **F5** để chạy `scenes/Main.tscn`.

> **Lưu ý**: Khi chạy trên Desktop/Editor, `AdManager` tự động dùng chế độ giả lập an toàn (`AdManagerNode.use_test_ids() == true`), hiển thị lớp phủ 1.2s cho Rewarded để bạn kiểm tra luồng thưởng `+$1500` mà không cần điện thoại thật.

---

## 2. Chạy Bộ Kiểm thử Tự động Headless

Dự án tích hợp bộ kiểm thử headless (`tests/run_tests.gd`) gồm **344 assertions** bao phủ: đạn đạo, độ giật, tản đạn động, va chạm AABB, máy trạng thái bot, song ngữ VI/EN, icon vũ khí, cấu hình AdMob & tài nguyên Store, toán học Joycon đa điểm, `Ctrl+Click` macOS, tự ngắm lại AWP, gồng ném lựu đạn, rơi/nhặt súng, Safe Area iOS, 6 bản đồ, phe phái 10v10, Đặt Bom C4, ngôi sao KillBadge, đếm ngược 3s, UI góc vuông 0px và Trình chỉnh sửa Joycon.

Lệnh chạy trên macOS:

```bash
HOME=/tmp/godot_home /Applications/Godot.app/Contents/MacOS/Godot \
  --headless --path /Users/minhthong/code/water-cat-dog \
  --script res://tests/run_tests.gd
```

Kết quả mong đợi:

```text
=== RESULTS: 344 passed, 0 failed ===
```

> **Mẹo**: Đặt `HOME=/tmp/godot_home` giúp cô lập `user://settings.cfg` để quá trình chạy test không ghi đè lên cài đặt cá nhân của bạn.

---

## 3. Cấu trúc Thư mục Mã nguồn

```text
water-cat-dog/
├── project.godot                # Cấu hình Engine, input map, [app_info], [admob], autoloads
├── export_presets.cfg           # Preset xuất Android (.aab), iOS (.ipa), Web (HTML5)
├── scenes/Main.tscn             # Scene gốc duy nhất (FpsGameController + GameUI)
├── scripts/
│   ├── core/                    # Lớp nghiệp vụ RefCounted: GameTypes, GameRules, MapData, Localization
│   ├── game/                    # FpsGameController (vòng lặp mô phỏng 60Hz)
│   ├── models/                  # ProceduralModels (lưới bo tròn, rig Chó/Mèo, VM, súng rơi, C4)
│   ├── world/                   # ProceduralTextures, ArenaBuilder (6 đấu trường)
│   ├── ui/                      # GameUI, TouchControls, CrosshairControl, RadarControl, KillBadgeControl, WeaponIcons
│   ├── audio/                   # TacticalAudioManager (22 WAV thủ tục + 12 giọng đọc)
│   ├── autoload/                # AdManagerNode (lớp bọc nạp động AdMob v5.1.0)
│   └── util/                    # AppInfo (đọc metadata từ project.godot)
├── assets/
│   ├── audio/voices/            # 12 tệp WAV giọng đọc thông báo CT/T
│   ├── fonts/                   # ui_font.ttf, ui_font_bold.ttf
│   └── icons/                   # Bộ icon App, Adaptive, App Store và Splash PNG
├── addons/                      # AdMob v5.1.0 + GMPShared (tự loại bỏ khi xuất Web)
├── store/                       # Icon Store, ảnh nổi bật, mô tả store, privacy policy, app-ads.txt
├── tools/bake_store_icons.gd    # Công cụ headless dựng PNG từ SVG
└── tests/run_tests.gd           # Bộ kiểm thử headless 344 assertions
```

---

## 4. Hướng dẫn Tác vụ Kỹ thuật Thường gặp (How-To)

### 4.1 Dựng lại toàn bộ Bộ Icon & Ảnh Store

Khi chỉnh sửa biểu trưng SVG trong `tools/bake_store_icons.gd`, chạy lệnh sau để dựng lại cả 9 tệp PNG:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script res://tools/bake_store_icons.gd
```

Tự động sinh mới:

- `assets/icons/ios_appstore_1024.png` (chuẩn `RGB8`, **không kênh alpha** — yêu cầu bắt buộc của App Store Connect)
- `assets/icons/icon_1024.png`, `icon_192.png`, `logo_splash.png`
- `assets/icons/adaptive_foreground_432.png`, `adaptive_background_432.png`, `adaptive_monochrome_432.png`
- `store/play_store_icon_512.png`, `store/feature_graphic_1024x500.png`

### 4.2 Thêm một Vũ khí mới

1. **Khai báo thông số** trong `scripts/core/GameTypes.gd`: thêm ID vào `ALL_WEAPON_IDS` (và `BUYABLE_WEAPON_IDS` nếu cho mua) rồi bổ sung cấu hình vào `WEAPONS` (slot, giá, sát thương, hệ số headshot/giáp/xuyên tường, RPM, recoil pattern, `equip_time`).
2. **Dựng mô hình 3D viewmodel & súng rơi** trong `scripts/models/ProceduralModels.gd` (`build_view_model()` và `build_world_weapon_pickup()`). Tuân thủ **CON-01**: chỉ dùng helper bo tròn (`_add_rbox`, `_add_cyl`, `_add_capsule`, `_add_spline_tube`, ...) — **0 `BoxMesh` thô** — và gắn đủ 2 bàn tay 5 ngón (`right_hand`, `left_hand`).
3. **Thêm thumbnail Kho Vũ Khí** trong `scripts/ui/WeaponIcons.gd` (`_svg_for_item()`).
4. **Ánh xạ âm thanh** trong `scripts/audio/TacticalAudio.gd` (`play_gunshot()` và `play_weapon_draw()`).
5. **Bổ sung chuỗi song ngữ** trong `scripts/core/Localization.gd` (`hint_<id>`, tùy chọn `name_<id>`) cho cả `"en"` và `"vi"`.
6. **Thêm kiểm thử** vào `tests/run_tests.gd` và chạy xác nhận xanh toàn bộ.

### 4.3 Thêm một Bản đồ mới

1. Đăng ký `map_id` mới vào `MapData.MAP_ORDER` (`scripts/core/MapData.gd`).
2. Khai báo dữ liệu trong `MapData._ensure_maps()` gồm:
   - `mode` (`GameTypes.MapMode.BOMB` hoặc `TEAM_BATTLE`)
   - `half_size`, `props`, `cover_spots`
   - `ct_spawns` và `t_spawns` (**bắt buộc đủ 10 điểm mỗi phe** để hỗ trợ 10v10)
   - `bomb_sites` (2 site `A` và `B` nếu là `BOMB`, hoặc `[]` nếu là `TEAM_BATTLE`)
   - `theme` (bầu trời, sương mù, nắng, texture sàn, tint, công trình điểm nhấn, `radar_bg`)
3. (Tùy chọn) Thêm nhánh dựng công trình điểm nhấn (`landmark`) trong `scripts/world/ArenaBuilder.gd`.
4. Thêm khóa `"map_<id>"` cho cả `"en"` và `"vi"` trong `scripts/core/Localization.gd`.
5. Cập nhật assertion số lượng bản đồ trong `tests/run_tests.gd` nếu tổng số bản đồ thay đổi.

### 4.4 Thêm hoặc sửa Chuỗi Giao diện (Song ngữ)

1. Luôn thêm khóa vào **cả hai** bảng `STRINGS["en"]` và `STRINGS["vi"]` trong `scripts/core/Localization.gd`.
2. Không dùng ký tự Unicode mà `assets/fonts/ui_font.ttf` không hỗ trợ (ví dụ tránh `▶` U+25B6 trên nút bấm).
3. Nếu chuỗi có chứa phím tắt desktop (`[B]`, `[Esc]`, `[E]`, `RMB`), hãy tạo thêm phiên bản `_touch` và chọn theo `is_touch_controls_active()` trong `GameUI.gd`.

### 4.5 Build và Chạy thử bản Web cục bộ

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-release "Web" build/web/index.html
cd build/web && python3 -m http.server 8000
```

Mở `http://localhost:8000/index.html` trên trình duyệt máy tính hoặc điện thoại.

---

## 5. Tiêu chuẩn Mã nguồn & Checklist Trước khi Commit

- Giữ lớp toán học/luật chơi trong `scripts/core/` thuần khiết và tránh cấp phát rác trong vòng lặp 60 Hz.
- Mọi style panel/nút/thanh trượt trong `GameUI.gd` phải đi qua `_style_box()` / `_style_button()` / `_style_progress_bar()` / `_style_slider()` để đảm bảo góc vuông `0px`.
- Tuyệt đối không chèn `BoxMesh` thô vào mô hình nhân vật/vũ khí trong `ProceduralModels.gd`.
- Không commit keystore thật, tệp `.env`, và tuyệt đối không tự bấm quảng cáo thật trên máy phát triển.
- Chạy `tests/run_tests.gd` đạt `0 failed` trước khi tạo commit hoặc xuất bản phát hành.

---

## Tài liệu liên quan

- [Hướng dẫn Setup AdMob từ A đến Z](./admob-setup.md)
- [Hướng dẫn Người chơi](./user-guide.md)
- [Sổ tay Phát hành & Vận hành](../05-operations-history/release-runbook.md)
