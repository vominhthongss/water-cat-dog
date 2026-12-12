# Sổ tay Phát hành & Vận hành (Release Runbook) — Water Cat Dog

> **Phạm vi**: Quy trình phát hành Production cho Web (HTML5), Android (Google Play `.aab`), iOS (App Store `.ipa`), kiểm duyệt AdMob/Pháp lý và vận hành xử lý sự cố.  
> **Nguồn cấu hình tập trung**: `project.godot` (`[application]` & `[app_info]`), `export_presets.cfg`, `scripts/autoload/ad_manager.gd`  
> **Ngôn ngữ**: [English](../../en/05-operations-history/release-runbook.md) | Tiếng Việt

---

## 1. Cổng Kiểm duyệt Trước Phát hành (Mọi nền tảng)

Trước khi đóng gói bất kỳ bản phát hành nào:

- [ ] **Bộ Kiểm thử Tự động**: Chạy headless test và xác nhận `0 failed`:
  ```bash
  HOME=/tmp/godot_home /Applications/Godot.app/Contents/MacOS/Godot \
    --headless --path /Users/minhthong/code/water-cat-dog \
    --script res://tests/run_tests.gd
  ```
- [ ] **Tăng Phiên bản**: Cập nhật `application/config/version` trong `project.godot` VÀ thông số từng nền tảng trong `export_presets.cfg`:
  - Android: `version/code` (tăng số nguyên) & `version/name`
  - iOS: `application/version` (số build nguyên) & `application/short_version`
- [ ] **Tài nguyên Store**: Kiểm tra icon và banner trong `assets/icons/` và `store/` còn mới nhất (chạy lại `tools/bake_store_icons.gd` nếu có sửa logo).
- [ ] **Khóa Package / Bundle ID**: `com.donutbitestudio.watercatdog` trong `export_presets.cfg` (**không thể thay đổi sau khi đã upload lên Store**).

---

## 2. Cổng Tuân thủ AdMob & Pháp lý (Chỉ Mobile)

- [ ] Điền **App ID** Android & iOS thật (có dấu `~`) vào `project.godot` mục `[admob]`.
- [ ] Điền **4 Ad Unit ID** thật (có dấu `/`, `interstitial` & `rewarded`) vào `PROD_IDS` trong `scripts/autoload/ad_manager.gd`.
- [ ] Xác nhận `const FORCE_TEST_IDS: bool = false` trong `scripts/autoload/ad_manager.gd`.
- [ ] Xác nhận `https://donutbitestudio.com/app-ads.txt` công khai dòng:
  ```text
  google.com, pub-4353954491556133, DIRECT, f08c47fec0942fa0
  ```
- [ ] Xác nhận trang Chính sách bảo mật tại `https://donutbitestudio.com/water-cat-dog/policy.html` truy cập được (mẫu trong `store/privacy_policy_template.md`).
- [ ] Xác nhận thông điệp **GDPR** (Android + iOS) và **IDFA explainer** (iOS) đã được **Publish** trong **AdMob → Privacy & messaging**.

---

## 3. Phát hành Web (`build/web/index.html`)

Preset `Web` trong `export_presets.cfg` đã loại bỏ `addons/*`, `tests/*`, `tools/*`, `store/*`, `docs/*`, `build/*`, `*.md`, tắt `thread_support` (chạy trực tiếp trên GitHub Pages và mọi static host không cần COOP/COEP header), đồng thời chèn thẻ viewport di động, `touch-action: none` và chặn menu chuột phải trên canvas.

### Build & Kiểm thử nhanh

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-release "Web" build/web/index.html
cd build/web && python3 -m http.server 8000
```

Kiểm tra tại `http://localhost:8000/index.html`:

- [ ] Trình duyệt Desktop: Pointer Lock hoạt động khi bấm vào đấu trường, âm thanh mở sau thao tác đầu tiên, chuyển mượt cả 6 bản đồ.
- [ ] Trình duyệt Di động (Safari iOS / Chrome Android): Tay cầm cảm ứng tự bật (`auto`), không cuộn/zoom nhầm, không bắn chuột giả khi chạm, Joycon Editor lưu và giữ nguyên bố cục sau khi tải lại trang.

---

## 4. Phát hành Android / Google Play (`build/android/CSCatDog.aab`)

### Cấu hình Preset đã chuẩn bị (`export_presets.cfg` → `preset.0`)

- Gradle Build (`export_format=1` → `.aab`), `min_sdk=24`, `target_sdk=36`
- Kiến trúc `armeabi-v7a` + `arm64-v8a`
- Package: `com.donutbitestudio.watercatdog`, `app_category=2` (Game), `screen/immersive_mode=true`
- Quyền: `INTERNET`, `ACCESS_NETWORK_STATE`, `VIBRATE`
- Bộ Icon: `icon_192.png` + Adaptive 432×432 Foreground / Background / Monochrome (`assets/icons/`)

### Các bước thực hiện

- [ ] Cài Godot 4.7.2 Export Templates và khai **Android SDK Path** + **JDK 17 Path** trong Editor Settings.
- [ ] Chạy **Project → Install Android Build Template…** (sinh `android/build/`, đã bỏ qua trong `.gitignore`).
- [ ] Tạo/trỏ release keystore **nằm ngoài thư mục repo** (vd `~/keystores/cscatdog-release.keystore`) vào **Project → Export → Android → Keystore → Release**.
- [ ] Cài bản **Debug `.apk`** lên máy Android thật và kiểm tra:
  - Rewarded `+$1500` (Kho Vũ Khí & Game Over) và Interstitial Game Over đều hiện nhãn **Test Ad**.
  - Âm thanh game tự tắt khi quảng cáo phát và khôi phục sạch sau khi đóng.
  - Theo dõi log qua `adb logcat -s godot poing-godot-admob`.
- [ ] Export Release `.aab` (**bỏ tick _Export With Debug_**) → `build/android/CSCatDog.aab`.
- [ ] Tải lên **Google Play Console**:
  - Icon `512×512`: `store/play_store_icon_512.png`
  - Ảnh nổi bật `1024×500`: `store/feature_graphic_1024x500.png`
  - Mô tả Việt–Anh: `store/store_listing.md`
  - **App Content**: khai _Yes, my app contains ads_, Privacy Policy URL, Data Safety theo AdMob, nhóm tuổi (13+ / không nhắm tới trẻ em dưới 13 tuổi).
  - Với tài khoản cá nhân mới: hoàn tất **Closed Testing** (tối thiểu 12 tester trong 14 ngày liên tục) trước khi nộp Production.

---

## 5. Phát hành iOS / App Store (`build/ios/CSCatDog.ipa`)

### Cấu hình Preset đã chuẩn bị (`export_presets.cfg` → `preset.1`)

- Kiến trúc `arm64`, `min_ios_version=15.0` (khớp yêu cầu AdMob SPM), `bundle_identifier="com.donutbitestudio.watercatdog"`
- Info.plist: `CFBundleDisplayName="Water Cat Dog"`, `ITSAppUsesNonExemptEncryption=false`, `UIRequiresFullScreen=true`, chuỗi song ngữ `NSUserTrackingUsageDescription`
- Tuân thủ cử chỉ & Safe Area: `suppress_ui_gesture=true`, căn lề tự động tránh Dynamic Island & Home Indicator ở mọi màn hình, tự `PAUSED` khi ẩn app / mất focus
- Quyền riêng tư: Khai báo đủ `PrivacyInfo.xcprivacy` cho AdMob + `SKAdNetworkItems` do plugin tự chèn
- App Icon `1024×1024` RGB8 không alpha (`assets/icons/ios_appstore_1024.png`) + Launch Storyboard `assets/icons/logo_splash.png`

### Các bước thực hiện

- [ ] Điền **App Store Team ID** (10 ký tự) trong **Project → Export → iOS**.
- [ ] Đảm bảo máy macOS cài **Xcode 26+ / iOS 26 SDK** (yêu cầu bắt buộc của Apple App Store từ 28/04/2026).
- [ ] Export Xcode project từ Godot → mở `.xcodeproj` trong **Xcode** → bật **Automatically manage signing** với Team của bạn.
- [ ] Kiểm thử trên iPhone thật ở **cả 2 chiều xoay ngang (Landscape Left & Right)**:
  - Xác nhận Dynamic Island không che Ra-đa/HUD và Home Indicator không đè nút cảm ứng/ô vũ khí.
  - Xác nhận hộp thoại ATT/IDFA, UMP consent và phát **Test Ad** bình thường.
  - Xác nhận ẩn app / có cuộc gọi tự động tạm dừng trận đấu (trong khi quay lại từ Rewarded Ad ở Kho Vũ Khí vẫn giữ mở Kho Vũ Khí).
- [ ] Chọn đích **Any iOS Device (arm64)** → **Product → Archive** → **Distribute App → App Store Connect**.
- [ ] Trên **App Store Connect**: chụp ảnh màn hình iPhone 6.9" (+ iPad 13" nếu giữ `targeted_device_family=2`), chọn **Age Rating (12+)**, khai **App Privacy** khớp với AdMob, kiểm thử qua **TestFlight** rồi bấm **Submit for Review**.

---

## 6. Giám sát Vận hành & Quy trình Rollback

- **Chẩn đoán Crash / Quảng cáo Android**: `adb logcat -s godot poing-godot-admob AndroidRuntime`
- **Xử lý sự cố AdMob trên bản thử nghiệm**: Kiểm tra định dạng `PROD_IDS` (`~` cho App ID, `/` cho Ad Unit ID) và bật tạm `FORCE_TEST_IDS = true` trên bản nội bộ để cô lập lỗi cấu hình console.
- **Rollback Web**: Triển khai lại thư mục `build/web/` từ commit git ổn định trước đó lên static host.
