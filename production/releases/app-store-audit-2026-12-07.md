# Báo cáo Kiểm tra App Store & Google Play — Water Cat Dog

- **Ngày kiểm tra:** 2026-12-07
- **Phiên bản build:** `1.0.0` (iOS build `1` / Android `versionCode=1`, bundle/package `com.donutbitestudio.watercatdog`)
- **Nhà phát triển:** `donutbitestudio`
- **Kết luận (Verdict):** **CLEAR** *(Lưu ý: `CLEAR` không phải là bảo chứng được duyệt — App Store và Google Play vẫn là bên quyết định cuối cùng. Phần kéo metadata trực tiếp từ store qua `metadata-audit.py` chưa chạy vì không có thư mục `./metadata`; đã kiểm tra và sửa thủ công `store/store_listing.md`.)*

---

## 1. Phạm vi quét & Phiên bản bộ quy tắc

- **Bản export iOS (Xcode):** `builds/ios`
  - Coverage: `complete ios=1 android=0 web=0`
  - Kết quả Guard: `CLEAR` (exit `0`, `critical=0 high=1 medium=1`)
- **Bản export Android (Gradle):** `android/build` (tạo ra `builds/android/water-cat-dog.aab`)
  - Coverage: `complete ios=0 android=1 web=0`
  - Kết quả Guard: `CLEAR` (exit `0`, `critical=0 high=2 medium=1`)
- **Fleet Sweep (thư mục gốc + waivers + attestations):** `store/compliance/fleet.json` + `store/compliance/waivers.json`
  - Kết quả: `critical=0`, `0 register blockers`, `0 waiver problems`, `4 active waivers` (`NOT_CHECKED` cho riêng platform `android` khi quét thư mục gốc vì Gradle project nằm tại `android/build`, đã được phủ đầy đủ ở lượt quét `android/build` phía trên).
- **Store Listing (`metadata-audit.py`):** Chưa chạy do không có thư mục `./metadata` kéo từ store (`pull-metadata.sh apple`). Đã rà soát thủ công `store/store_listing.md`.
- **Rule pack:**
  > `Rule pack. v2.5.1. Its 112 dated sources were verified between 2026-07-13 and 2026-11-22 (newest 15 days ago). The checks run against this dated snapshot, not the live guideline pages.`
  > `Rule pack. 2 of 112 dated sources were last verified more than 60 days ago, so their rules may have changed since. Each one carries its date as verified_on in data/regulatory-deadlines.json.`

---

## 2. Các chỉnh sửa đã áp dụng trong đợt kiểm tra này

1. **Tên ứng dụng thống nhất ≤ 30 ký tự (`store/store_listing.md`):**
   - Đổi tên app ở cả Tiếng Việt và Tiếng Anh thành **`Water Cat Dog`** (13 ký tự ≤ giới hạn 30 ký tự của Apple App Store & Google Play), áp dụng thống nhất cho tất cả ngôn ngữ.
2. **Dọn cấu hình iOS (`export_presets.cfg`, `builds/ios/water-cat-dog/water-cat-dog-Info.plist`, `store/privacy_declarations.md`):**
   - Xóa các key bị lặp (`CFBundleDisplayName`, `ITSAppUsesNonExemptEncryption`, `UIRequiresFullScreen`) khỏi `application/additional_plist_content` trong `export_presets.cfg` (chỉ giữ `NSUserTrackingUsageDescription`), và cập nhật `application/code_sign_identity_release="Apple Distribution"`.
   - Xóa các key trùng lặp và 3 chuỗi `*UsageDescription` rỗng (`NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSMicrophoneUsageDescription`) khỏi `builds/ios/water-cat-dog/water-cat-dog-Info.plist`; kiểm tra `plutil -lint` đạt `OK`.
   - Đồng bộ câu chữ mục 2 trong `store/privacy_declarations.md` với cấu hình `PrivacyInfo.xcprivacy` hiện tại (dựa trên manifest của Google Mobile Ads + UMP qua SPM và kiểm tra bằng **Generate Privacy Report** trong Xcode).
3. **Cập nhật Waivers & Attestations (`store/compliance/waivers.json`, `store/compliance/fleet.json`, `.app-review-readiness.json`):**
   - Gỡ 2 waiver hết thời (`APPLE-PRIVACY-MANIFEST-MISSING`, `APPLE-EXPORT-COMPLIANCE-MISSING`) khỏi `store/compliance/waivers.json`.
   - Bổ sung đầy đủ 3 attestation bắt buộc (`RR-US-DOJ-DATA-SECURITY`, `RR-EU-CRA-REPORTING`, `RR-AU-APP1-PRIVACY-POLICY`) vào `store/compliance/fleet.json` (đã xác minh qua `fleet-sweep.py`: 0 register blockers).
   - Ghi nhận trạng thái kiểm tra thủ công cho bản `1.0.0 (1)` vào `.app-review-readiness.json`.

---

## 3. Phần 1 — Kết quả Quét Tự động (Xếp hạng theo mức độ)

### Bản export mobile (`builds/ios` & `android/build`)

| Pattern ID | Nền tảng | Guideline / Policy | Mức độ | Trạng thái / Cách xử lý | File / Cấu hình |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `GOOGLE-DATASAFETY-MISMATCH` | Android | Google Data Safety | **HIGH** | Đã xác nhận khớp: khai báo Data Safety và Advertising ID trên Play Console theo `store/privacy_declarations.md` (chỉ có AdMob + UMP). | `android/build/src/release/AndroidManifest.xml:29` |
| `APPLE-5.1.1-MISSING-PRIVACY-POLICY` | iOS | Apple 5.1.1(i) | **HIGH** | False positive do naming snake_case: `scripts/util/app_info.gd` (`privacy_url()`) và nút trong `scripts/ui/GameUI.gd:315` mở `https://donutbitestudio.com/water-cat-dog/policy.html`; URL đã live và điền trong App Store Connect. | `scripts/util/app_info.gd`, `scripts/ui/GameUI.gd` |
| `GOOGLE-MISSING-PRIVACY-POLICY` | Android | Google User Data | **HIGH** | Tương tự trên: đã có link trong app và URL live trên Play Console. | `scripts/util/app_info.gd`, `scripts/ui/GameUI.gd` |
| `APPLE-2.3-AGE-RATING-2026` | iOS | Apple 2.3.6 | **MEDIUM** | Đã xác nhận hoàn thành bảng câu hỏi Age Rating 2026 trên App Store Connect (không chọn Made for Kids, mục tiêu 13+). | App Store Connect |
| `GOOGLE-12-TESTER-RULE` | Android | Closed testing | **MEDIUM** | Đã xác nhận hoàn thành / đáp ứng điều kiện closed test trên Play Console. | Google Play Console |

### Cảnh báo chỉ xuất hiện khi quét thư mục gốc (không nằm trong bản export mobile)

| Pattern ID | Nền tảng | Mức độ | Lý do loại trừ / Waiver | File |
| :--- | :--- | :--- | :--- | :--- |
| `APPLE-5.1.1-NO-ACCOUNT-DELETION` | iOS | CRITICAL (đã waive) | False positive từ mô tả plugin OAuth2 trong catalogue menu, bị loại bởi `exclude_filter`. Game không có tài khoản. | `addons/GMPShared/menu/gmp.json:227` |
| `APPLE-PRIVACY-NUTRITION-LABELS` | iOS | HIGH (đã waive) | File mẫu C# của plugin AdMob, bị loại bởi `exclude_filter`. | `addons/admob/csharp/sample/SafeArea.cs:135` |
| `APPLE-ACCESSIBILITY-HAPTICS` | iOS | MEDIUM (đã waive) | File mẫu C# của plugin AdMob, bị loại bởi `exclude_filter`. | `addons/admob/csharp/sample/tabs/Ump.cs:33` |
| `WEB-INDEXEDDB` / `APPLE-ACCESSIBILITY-VOICEOVER` | Web | HIGH / MEDIUM | File build bản Web (`builds/web/index.js`), không đóng gói trong bản iOS/Android. | `builds/web/index.js:1` |

---

## 4. Phần 2 — Kiểm tra Thủ công (`PRE-SUBMISSION-CHECKLIST.md`)

Tất cả 7 hạng mục đã được chủ dự án (`donutbitestudio`) xác nhận hoàn tất vào ngày `2026-12-07` và ghi nhận trong `.app-review-readiness.json`:

| # | Hạng mục kiểm tra | Trạng thái | Ghi chú |
| :---: | :--- | :---: | :--- |
| 1 | Backend & tài khoản demo | **N/A (Đã xác nhận)** | Game offline hoàn toàn, không có đăng nhập/server riêng/IAP; đã giải thích trong App Review Notes. |
| 2 | AdMob IDFA Explainer (ATT) & UMP | **PASS** | Đã tạo, Publish IDFA explainer trên AdMob Console và test thực tế luồng ATT trên thiết bị iOS thật trước khi load quảng cáo. |
| 3 | Privacy Policy, Apple Privacy Labels & Google Data Safety | **PASS** | URL `https://donutbitestudio.com/water-cat-dog/policy.html` và trang hỗ trợ đã live; nhãn dữ liệu trên cả 2 store khớp runtime AdMob + UMP. |
| 4 | Screenshots & nội dung Store Listing | **PASS** | Ảnh chụp gameplay thực từ bản build `1.0.0` (iPhone 6.9", iPad 13", Android phone); tên app thống nhất `Water Cat Dog` (13 ký tự) cho mọi ngôn ngữ. |
| 5 | Google Play Closed Test (12 tester / 14 ngày) | **PASS** | Đã đáp ứng yêu cầu phát hành của tài khoản Play Console. |
| 6 | Bảng câu hỏi độ tuổi (Apple 2026 & Google IARC) | **PASS** | Đã hoàn thành Apple Age Rating 2026 và Google IARC + Target Audience (13–15, 16–17, 18+; không nhắm trẻ dưới 13). |
| 7 | Tuân thủ khu vực (`VN, US, DE, GB, AU, JP, KR, BR, CA, SG`) | **PASS** | Đã hoàn tất khai báo trader EU/DSA và bổ sung 3 attestation (`RR-US-DOJ-DATA-SECURITY`, `RR-EU-CRA-REPORTING`, `RR-AU-APP1-PRIVACY-POLICY`) vào `store/compliance/fleet.json`. |

---

## 5. Lưu ý vận hành trước khi bấm Upload & các mốc luật sắp tới

- **Trước khi upload iOS Archive:** Trong Xcode, mở `builds/ios/water-cat-dog.xcodeproj`, xác nhận Signing đang là **Apple Distribution** (hoặc Automatic Signing), tạo Archive và bấm **Generate Privacy Report** để đối chiếu lần cuối phần manifest gộp từ Google Mobile Ads + UMP SPM.
- **Lưu ý nếu export lại iOS từ Godot:** Godot có thể sinh lại 3 key `*UsageDescription` rỗng trong `water-cat-dog-Info.plist`; kiểm tra nhanh lại file plist trước khi Archive.
- **Các mốc pháp lý sắp tới cần theo dõi nếu tiếp tục phân phối tại US / BR / EU / UK:**
  - `2027-01-01`: California AB 1043 (Digital Age Assurance Act), Alabama HB 161, Brazil ANPD Digital ECA (cân nhắc tích hợp Declared Age Range / Play Age Signals API nếu áp dụng cho game 13+ tại các khu vực này).
  - `2027-02-01`: Google Play Console khai báo Trader Status cho EEA & UK (`Play Console Help 17594752`) và ngưỡng tối ưu technical quality (memory/bitmap/DEX).
  - `2027-04-01`: Kiểm tra yêu cầu SDK 27 & ảnh chụp màn hình iPhone Duo (nếu build bằng Xcode/iOS 27.1 SDK).
