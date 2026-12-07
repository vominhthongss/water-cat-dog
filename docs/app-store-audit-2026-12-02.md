# Báo cáo kiểm toán tuân thủ App Store & Google Play — Water Cat Dog

- **Ngày kiểm toán:** 2026-12-02
- **Dự án:** `water-cat-dog` (Godot 4.7.2, GDScript + Poing Studios AdMob SDK)
- **Nền tảng mục tiêu:** iOS (App Store) & Android (Google Play)
- **Khu vực phát hành:** VN, US, EU, UK, AU (và DE, JP, KR, BR, CA, SG theo `store/compliance/fleet.json`)
- **Rule pack:** `Rule pack. v2.5.1. Its 112 dated sources were verified between 2026-07-13 and 2026-11-22 (newest 10 days ago). The checks run against this dated snapshot, not the live guideline pages. 2 of 112 dated sources were last verified more than 60 days ago, so their rules may have changed since.`

## Kết luận tổng thể (Verdict): CLEAR

- **Mã nguồn & bản export iOS/Android:** **0 lỗi Critical** trên cả hai bản export (`builds/ios` và `android/build`).
- **Kiểm thử tự động trong Godot:** **557 passed, 0 failed** (`tests/run_tests.gd`).
- **Lưu ý quan trọng:** Trạng thái `CLEAR` xác nhận không còn rủi ro nghiêm trọng nào có thể phát hiện qua quét tự động và checklist thủ công, **không phải bảo đảm tuyệt đối 100% đậu review** từ Apple hoặc Google. Trước khi bấm Submit, cần export lại bản build mới nhất và hoàn tất các khai báo trên Console/Web bên dưới.

---

## 1. Kết quả quét tự động (Automated Scan)

| Phạm vi quét                     | Coverage                         |     Critical |         High |         Medium | Kết quả                                             |
| -------------------------------- | -------------------------------- | -----------: | -----------: | -------------: | --------------------------------------------------- |
| `builds/ios` (Xcode export)      | `complete ios=1 android=0 web=0` |            0 |            1 |              1 | **CLEAR**                                           |
| `android/build` (Gradle project) | `complete ios=0 android=1 web=0` |            0 |            2 |              1 | **CLEAR**                                           |
| Root repo (tham chiếu)           | `complete ios=1 android=0 web=0` | 2 _(waived)_ | 3 _(waived)_ | 2 _(1 waived)_ | False positive từ file `addons/` bị loại khi export |

### Xác minh cấu hình bản export

- **iOS `builds/ios/water-cat-dog/water-cat-dog-Info.plist`:** `plutil -lint` **OK**. Có đủ `ITSAppUsesNonExemptEncryption=false`, `GADApplicationIdentifier`, `SKAdNetworkItems`, `NSUserTrackingUsageDescription`.
- **iOS `builds/ios/PrivacyInfo.xcprivacy`:** `plutil -lint` **OK**. Đã khai báo `NSPrivacyAccessedAPITypes` (`FileTimestamp`, `SystemBootTime`, `DiskSpace`).
- **Android `android/build/config.gradle`:** `compileSdk=36`, `targetSdk=36`, `minSdk=24` (đạt yêu cầu API level mới nhất của Google Play).
- **Giải trình các cảnh báo `[HIGH]` / `[MEDIUM]` trên bản export:**
  - `APPLE-5.1.1-MISSING-PRIVACY-POLICY` & `GOOGLE-MISSING-PRIVACY-POLICY`: False positive do code GDScript đã được đóng gói trong `water-cat-dog.pck` (trong game đã có nút Privacy Policy trỏ tới `policy.html` và nút UMP Ad Privacy trong `scripts/ui/GameUI.gd`).
  - `GOOGLE-DATASAFETY-MISMATCH` (`src/debug/AndroidManifest.xml:29`): Nhắc xác minh biểu mẫu Data Safety do có AdMob SDK (đã xác nhận khớp thực tế).
  - `APPLE-2.3-AGE-RATING-2026` & `GOOGLE-12-TESTER-RULE`: Nhắc xác minh thủ công (đã hoàn tất).

---

## 2. Các hạng mục đã sửa trong đợt kiểm toán này

1. **Haptic phản hồi trên UI & nút điều khiển cảm ứng (Apple HIG):**
   - `scripts/ui/GameUI.gd`: Thêm `_trigger_ui_haptic` (`Input.vibrate_handheld`, chỉ chạy trên mobile và tắt khi chạy `headless`) và gắn vào nút trong `_style_button`.
   - `scripts/ui/TouchControls.gd`: Thêm `_trigger_touch_haptic` cho các nút thao tác cảm ứng (`fire`, `bomb`, và các nút còn lại).
2. **Android Edge-to-Edge cho `targetSdk=36`:**
   - `export_presets.cfg`: Bật `screen/edge_to_edge=true` cho preset Android.
3. **Bổ sung điều khoản quyền riêng tư khu vực (EU/UK/AU/US):**
   - `store/privacy_policy_template.md`: Thêm mục quyền rút lại đồng ý GDPR/UMP (phản hồi trong 30 ngày), Australia Privacy Act (không có quyết định tự động), và quyền tắt cá nhân hóa quảng cáo tại Mỹ.
4. **Cập nhật đường dẫn waiver bị lệch:**
   - `store/compliance/waivers.json`: Cập nhật lại 2 đường dẫn file C# sample của plugin AdMob (`addons/admob/csharp/sample/SafeArea.cs:135` và `addons/admob/csharp/sample/tabs/Ump.cs:33`).

---

## 3. Kiểm tra thủ công (Manual Pre-Submission Checks)

| Hạng mục                                       | Trạng thái | Ghi chú                                                                        |
| ---------------------------------------------- | ---------- | ------------------------------------------------------------------------------ |
| Backend & Tài khoản demo                       | **N/A**    | Game offline hoàn toàn, không đăng nhập, không backend                         |
| Privacy Policy & Privacy Labels / Data Safety  | **PASS**   | Trang `policy.html` hoạt động; khai báo trên Apple/Google khớp với AdMob + UMP |
| Ảnh chụp màn hình, mô tả & Kiếm tiền           | **PASS**   | Ảnh chụp thực tế từ bản build; chỉ dùng quảng cáo, không IAP/loot box          |
| Apple Age Rating 2026                          | **PASS**   | Đã trả lời bảng câu hỏi phân loại độ tuổi mới                                  |
| Google Play Closed Test (12 testers / 14 ngày) | **PASS**   | Đã hoàn tất                                                                    |
| Kiểm thử trên thiết bị thật                    | **PASS**   | Đã test trên thiết bị iOS và Android thật                                      |

---

## 4. Việc cần làm trước khi bấm Submit & Mốc pháp lý 2026–2027

### Trước khi upload build

- [ ] **Export lại bản mới nhất** cho cả iOS và Android từ Godot để bao gồm các sửa đổi mới nhất (`screen/edge_to_edge=true`, haptic trên UI/TouchControls). _(Lưu ý: `export_presets.cfg` đang xuất ra `build/...`, khác với thư mục `builds/...` cũ)._
- [ ] **Đồng bộ chính sách quyền riêng tư:** Đưa phần EU/UK/AU/US mới thêm từ `store/privacy_policy_template.md` lên trang live `https://donutbitestudio.com/water-cat-dog/policy.html`.
- [ ] **EU DSA Trader / Non-Trader:** Hoàn tất khai báo tư cách Trader / Non-Trader trên cả App Store Connect (xác thực 2FA) và Google Play Console (hạn chót Play Console: `2027-02-01`).
- [ ] **AdMob GDPR/UMP:** Xác nhận đã bật thông điệp đồng ý GDPR/UMP cho khu vực EEA + UK trong AdMob Console.
- [ ] **Kiểm tra metadata cửa hàng (khuyến nghị):** Nếu cần rà soát từ khóa/mô tả trước khi gửi duyệt, tải metadata về và chạy `metadata-audit.py`.

### Mốc pháp lý cần theo dõi (theo vùng phát hành)

- **2026-12-01 (Google Play — Nhật Bản):** Kiểm tra mục Play Console payments authorization (nếu tài khoản có phát sinh thanh toán tại Nhật; game thuần quảng cáo chỉ cần xác nhận không bị cảnh báo trong Console).
- **2026-12-10 (Úc):** Privacy Act 1988 (APP 1.7–1.9) và Children's Online Privacy Code.
- **2027-01-01 (Mỹ — California AB 1043 / Alabama HB 161):** Yêu cầu xác minh độ tuổi ở cấp độ cửa hàng/ứng dụng.
- **2027-02-01 (Google Play — Toàn cầu & EEA/UK):** Khai báo Trader status và ngưỡng tối ưu chất lượng kỹ thuật (memory, bitmap, DEX).
