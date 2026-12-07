# Hướng dẫn Setup Quảng cáo AdMob từ A đến Z — CS Cat Dog

> **Phương pháp**: Diátaxis (Hướng dẫn thực hành)  
> **Plugin**: Poing Studios AdMob `v5.1.0` (`addons/admob/`, đã cài sẵn cho Godot 4.7.2 Android & iOS)  
> **Ngôn ngữ**: [English](../../en/03-guides/admob-setup.md) | Tiếng Việt

---

## Tóm tắt nhanh — Chỉ có 4 vị trí cần sửa trong Mã nguồn

| #   | Vị trí                                                 | Nội dung cần cập nhật                                                                |
| --- | ------------------------------------------------------ | ------------------------------------------------------------------------------------ |
| 1   | `scripts/autoload/ad_manager.gd`                       | 4 Ad Unit ID thật trong `PROD_IDS` (`interstitial` và `rewarded` cho Android & iOS). |
| 2   | `project.godot` → `[admob]` (`general/android/app_id`) | Android App ID thật (có dấu `~`).                                                    |
| 3   | `project.godot` → `[admob]` (`general/ios/app_id`)     | iOS App ID thật (có dấu `~`).                                                        |
| 4   | `project.godot` → `[app_info]`                         | `website` + `privacy_policy_path` trỏ đến trang Chính sách bảo mật thật.             |

> **Plugin đã cài sẵn**: `addons/admob/` (`v5.1.0`) và `addons/GMPShared/` đã có đủ thư viện Android & iOS. Không cần cài lại.

---

## 1. Kiến trúc Quảng cáo đã tích hợp

**Đã loại bỏ hoàn toàn quảng cáo Banner** để tối ưu trải nghiệm FPS màn hình ngang (tránh che HUD/nút cảm ứng, tránh chạm nhầm gây phạt Invalid Traffic và giảm tiêu thụ RAM WebView trên máy cấu hình thấp).

| #   | Định dạng                    | Vị trí hiển thị                                            | Cơ chế & Tần suất                                                                                                                                                                                                  |
| --- | ---------------------------- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 1   | **Rewarded** (Chủ lực)       | Nút **XEM QC · +$1500** trong Kho Vũ Khí (`Buy Menu`)      | Người chơi chủ động bấm; xem xong gọi `game.grant_ad_bonus_cash(1500)` (trần `$16,000`) và hiện Toast xác nhận.                                                                                                    |
| 2   | **Rewarded** (Chủ lực)       | Nút **XEM QC · +$1500 TRẬN SAU** ở màn hình `GAMEOVER`     | Người chơi tự nguyện bấm (tối đa 1 lần/màn Game Over); gọi `game.queue_next_match_bonus_cash(1500)` cho trận kế tiếp.                                                                                              |
| 3   | **Interstitial** (Phụ trợ)   | Nút **Chơi lại** / **Menu chính** từ màn hình `GAMEOVER`   | Chỉ kích hoạt tại điểm dừng tự nhiên sau trận — **tuyệt đối không chèn giữa các hiệp**. Giới hạn: `INTERSTITIAL_SESSION_GRACE = 120.0s`, `INTERSTITIAL_MIN_INTERVAL = 180.0s`, `INTERSTITIAL_MAX_PER_SESSION = 6`. |
| 4   | **Consent (UMP/GDPR) + ATT** | Khi khởi động + nút **TÙY CHỌN QUẢNG CÁO** ở Title & Pause | Xin đồng ý trước khi gọi `MobileAds.initialize()`. Nút tùy chọn chỉ hiện khi `privacy_options_required() == true` (người dùng vùng EEA/UK).                                                                        |

Các cơ chế bảo vệ khác trong `scripts/autoload/ad_manager.gd`:

- Thiết lập mức nội dung tối đa `MAX_AD_CONTENT_RATING = "T"` qua `RequestConfiguration`.
- Tự động gọi `TacticalAudio.set_ad_mute(true)` khi mở quảng cáo toàn màn hình và bật lại ngay khi đóng.
- `set_ads_removed(true)` lưu `[ads] removed=true` vào `user://settings.cfg` và hủy Interstitial đang chờ (sẵn sàng cho IAP Gỡ quảng cáo).

---

## 2. Chế độ Test vs. Release

`AdManagerNode.use_test_ids()` đánh giá biểu thức `FORCE_TEST_IDS or OS.is_debug_build()`:

- **Godot Editor / Export With Debug**: Tự động dùng `TEST_IDS` công khai của Google (hiện nhãn **Test Ad**), hoàn toàn an toàn khi phát triển và QA.
- **Bản Release** (bỏ tick _Export With Debug_): Tự động dùng `PROD_IDS`.
- **Thử nghiệm nội bộ bản Release (TestFlight / Closed Track)**: Đặt tạm `const FORCE_TEST_IDS: bool = true` trong `scripts/autoload/ad_manager.gd`, sau đó **nhớ trả về `false`** trước khi nộp bản Production.
- **Bản Web**: Preset `Web` loại bỏ toàn bộ `addons/*`. Nhờ `ad_manager.gd` nạp class plugin động qua `ProjectSettings.get_global_class_list()`, bản Web biên dịch và chạy sạch hoàn toàn không lỗi.

---

## 3. Tạo App & Ad Unit trên Google AdMob Console

1. Truy cập [https://admob.google.com](https://admob.google.com) → **Apps → Add app**:
   - Tạo app **Android** (`CS Cat Dog`) → lấy **Android App ID** (`ca-app-pub-XXXX~YYYY`).
   - Tạo app **iOS** (`CS Cat Dog`) → lấy **iOS App ID** (`ca-app-pub-XXXX~ZZZZ`).
2. Trong **mỗi** app, vào **Ad units → Add ad unit**, tạo **2 đơn vị**:
   - **Interstitial** (vd: `cs_interstitial`)
   - **Rewarded** (vd: `cs_rewarded`)
3. Dán **2 App ID** vào `project.godot` mục `[admob]`:
   - `general/android/app_id="..."`
   - `general/ios/app_id="..."`
4. Dán **4 Ad Unit ID** vào `PROD_IDS` trong `scripts/autoload/ad_manager.gd`.

> **Lưu ý quan trọng về Chính sách**:
>
> - **App ID** có dấu ngã (`~`); **Ad Unit ID** có dấu gạch chéo (`/`). Thiếu hoặc dán nhầm App ID sẽ khiến app crash ngay khi mở trên Android/iOS.
> - **Tuyệt đối không tự bấm quảng cáo thật trên thiết bị của bạn.** Hãy đăng ký Advertising ID / IDFA máy thử vào **AdMob → Settings → Test devices**.

---

## 4. Chính sách Bảo mật, GDPR/UMP, ATT & `app-ads.txt`

1. **`app-ads.txt`**: Đặt `store/app-ads.txt` lên gốc domain nhà phát triển (`https://donutbitestudio.com/app-ads.txt`):
   ```text
   google.com, pub-4353954491556133, DIRECT, f08c47fec0942fa0
   ```
   _(Thay Publisher ID nếu bạn phát hành dưới tài khoản AdMob khác.)_
2. **Trang Chính sách bảo mật**: Xuất bản từ mẫu `store/privacy_policy_template.md` tại `https://donutbitestudio.com/water-cat-dog/policy.html` (hoặc cập nhật `[app_info]` trong `project.godot`).
3. **AdMob Privacy & Messaging**:
   - Trong **AdMob → Privacy & messaging**, tạo và **Publish** thông điệp **European regulations (GDPR)** cho cả Android và iOS.
   - Tạo và **Publish** thông điệp **IDFA explainer (ATT)** cho iOS (`export_presets.cfg` đã khai sẵn `NSUserTrackingUsageDescription` song ngữ và khai báo dữ liệu `PrivacyInfo.xcprivacy`).

---

## 5. Gỡ lỗi Log AdMob trên Điện thoại

Xem log trực tiếp trên Android bằng ADB:

```bash
adb logcat -s godot poing-godot-admob
```

Xác minh trước khi phát hành:

- Bản Debug `.apk` / Xcode debug hiển thị nhãn **Test Ad** ở Rewarded Kho Vũ Khí, Rewarded Game Over và Interstitial Game Over.
- Đảm bảo `FORCE_TEST_IDS == false` và cả 4 mã `PROD_IDS` đều là ID thật trước khi đóng gói nộp Store.
