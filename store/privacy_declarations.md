# Khai báo quyền riêng tư — Water Cat Dog

Nguồn sự thật: SDK duy nhất thu thập dữ liệu là **Google Mobile Ads (AdMob) + UMP**, plugin Poing
Studios v5.1.0. Không bật mediation nào (`project.godot` → `mediation/* = false`). Không có tài khoản,
không có server riêng, cài đặt chỉ lưu trên máy (`user://settings.cfg`).

Nếu sau này bật thêm mạng mediation, Firebase, analytics… thì phải sửa lại cả 3 chỗ: file này,
`export_presets.cfg` (mục `privacy/*` của preset iOS) và form trên 2 store.

---

## 1. iOS — bật hộp thoại ATT (bắt buộc làm trong AdMob console)

Game không gọi ATT bằng code riêng; UMP SDK tự hiện màn giải thích rồi hộp thoại ATT của Apple.

1. AdMob → **Quyền riêng tư và thông báo** (Privacy & messaging) → **IDFA explainer** (Thông báo giải thích IDFA).
2. Tạo thông báo cho app iOS `com.donutbitestudio.watercatdog`, ngôn ngữ Tiếng Việt + English.
3. Bấm **Publish**. Chưa publish thì hộp thoại ATT sẽ KHÔNG hiện → Apple từ chối (2.1 / 5.1.2).
4. Kiểm tra trên máy thật (iOS 14.5+): xóa app, cài lại → mở game → thấy màn giải thích → hộp thoại
   "Cho phép Water Cat Dog theo dõi…?". Nếu đã từng trả lời: Cài đặt → Quyền riêng tư → Theo dõi để reset.
5. Ghi chú cho người duyệt (App Review Notes):
   > The App Tracking Transparency prompt is shown on first launch, before any ad is requested,
   > via Google's User Messaging Platform. It appears again only after reinstalling the app.

Phía code đã sẵn: `export_presets.cfg` có `NSUserTrackingUsageDescription`; `scripts/autoload/ad_manager.gd` chờ người chơi trả lời xong mới khởi tạo SDK quảng cáo. Manifest cấp app (`PrivacyInfo.xcprivacy`) đặt `privacy/tracking_enabled=false` và `NSPrivacyCollectedDataTypes` rỗng vì mã nguồn game không tự thu thập hay theo dõi dữ liệu (Google Mobile Ads 13.9.0 và UMP 3.1.0 tự đóng gói `PrivacyInfo.xcprivacy` riêng qua SPM và Xcode sẽ tự gộp khi tạo Privacy Report; đặt `NSPrivacyTracking=true` mà để trống `NSPrivacyTrackingDomains` sẽ bị Apple chặn với lỗi `ITMS-91064`).

---

## 2. Apple — App Privacy (Nhãn dinh dưỡng quyền riêng tư) trên App Store Connect

Khớp với hành vi thu thập thực tế của Google Mobile Ads SDK + UMP (xác nhận qua Xcode → Archive → **Generate Privacy Report** khi gộp `PrivacyInfo.xcprivacy` của SDK qua SPM).

**Do you or your third-party partners collect data from this app?** → **Yes**

| Loại dữ liệu (Apple) | Thu thập | Mục đích | Liên kết với danh tính | Dùng để theo dõi |
| --- | --- | --- | --- | --- |
| Location → **Coarse Location** | Có | Third-Party Advertising | Không | Không |
| Identifiers → **Device ID** (IDFA) | Có | Third-Party Advertising | Không | **Có** |
| Usage Data → **Product Interaction** | Có | Third-Party Advertising | Không | Không |
| Usage Data → **Advertising Data** | Có | Third-Party Advertising | Không | **Có** |
| Diagnostics → **Crash Data** | Có | App Functionality | Không | Không |
| Diagnostics → **Performance Data** | Có | App Functionality | Không | Không |

Không thu thập: Contact Info, Health & Fitness, Financial Info, Precise Location, Sensitive Info,
Contacts, User Content, Browsing/Search History, **User ID**, Purchases, Other Data.

Kết quả hiển thị trên store: "Data Used to Track You: Identifiers, Usage Data" và
"Data Not Linked to You: Location, Identifiers, Usage Data, Diagnostics".

---

## 3. Google Play — Data safety

**Does your app collect or share any of the required user data types?** → **Yes**
**Is all of the user data collected by your app encrypted in transit?** → **Yes** (AdMob dùng HTTPS)
**Do you provide a way for users to request that their data is deleted?** → **No** — game không có tài khoản
và không lưu dữ liệu trên server riêng; dữ liệu quảng cáo do Google xử lý (người chơi reset Advertising ID trong
Cài đặt Android). Không cần form xóa tài khoản vì không có tạo tài khoản.

| Loại dữ liệu (Play) | Collected | Shared | Ephemeral | Bắt buộc / Tùy chọn | Mục đích |
| --- | --- | --- | --- | --- | --- |
| Location → **Approximate location** (từ IP) | Có | Có (Google) | Không | Bắt buộc | Advertising or marketing, Fraud prevention |
| Device or other IDs → **Advertising ID** | Có | Có (Google) | Không | Bắt buộc | Advertising or marketing, Analytics, Fraud prevention |
| App activity → **App interactions** | Có | Có (Google) | Không | Bắt buộc | Advertising or marketing, Analytics |
| App info and performance → **Crash logs** | Có | Có (Google) | Không | Bắt buộc | Analytics |
| App info and performance → **Diagnostics** | Có | Có (Google) | Không | Bắt buộc | Analytics |

Theo hướng dẫn Data safety của Google Mobile Ads SDK (developers.google.com/admob/android/privacy/play-data-disclosure).
Kiểm lại trang đó trước khi nộp vì Google có thể cập nhật.

**Advertising ID declaration** (Play Console → App content → Advertising ID): **Yes, uses Advertising ID** →
mục đích: Advertising or marketing, Analytics. Thư viện `play-services-ads` (Gradle tải khi build) tự thêm
quyền `com.google.android.gms.permission.AD_ID` lúc merge manifest; mở APK/AAB đã build để xác nhận.

**Ads** (App content → Ads): **Yes, my app contains ads**.

---

## 4. Đối tượng người chơi (13+)

Xem mục "Đối tượng & độ tuổi" trong `store/store_listing.md`.

---

## 5. Kiểm tra tuân thủ bằng App Store Compliance Playbook

`store/compliance/waivers.json` ghi các lỗi scanner báo nhầm (có lý do, bằng chứng, hết hạn 2027-05-31).
`store/compliance/fleet.json` khai app, nền tảng, khu vực và các bước tài khoản (đổi `false` → `true` khi xong).
Chạy từ thư mục gốc repo này, `PB` là thư mục `tools/vendor/app-store-compliance` của repo template-game-building:

```bash
python3 PB/scripts/fleet-sweep.py store/compliance/fleet.json --waivers store/compliance/waivers.json
```

Khi đổi code/plugin mà scanner báo lỗi ở chỗ mới, waiver cũ không che được: phải xem lại, không chép waiver.
