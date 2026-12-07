# Test Cases: S07 — Localization, AdMob & Release Config

- **Story:** S07 — Localization, AdMob & Release Config (`Localization.gd`, `ad_manager.gd`, `app_info.gd`, `export_presets.cfg`, `store/`)
- **Story Type:** Config/Data + Integration
- **Evidence/Output Location:** `production/qa/test-cases/s07-localization-admob-release-cases.md` (Manual AC Walk log; hỗ trợ bổ sung bởi `tests/run_tests.gd`)
- **Gate Level:** WAIVED — Manual AC Walk (`qa.level: minimal`)

---

## TC-S07-01: Chuyển đổi đầy đủ 7 ngôn ngữ (`VI`, `EN`, `JP`, `KR`, `SC`, `TC`, `Thai`) & Kiểm tra Font Subset

- **Preconditions:**
  - Khởi chạy game sạch, mở màn hình Main Menu / Settings nơi có bộ chọn ngôn ngữ.
- **Steps:**
  1. Lần lượt chuyển qua cả 7 ngôn ngữ được hỗ trợ: Tiếng Việt (`VI`), Tiếng Anh (`EN`), Tiếng Nhật (`JP`), Tiếng Hàn (`KR`), Tiếng Trung Giản thể (`SC`), Tiếng Trung Phồn thể (`TC`), và Tiếng Thái (`Thai`).
  2. Ở mỗi ngôn ngữ, kiểm tra lần lượt ít nhất 4 màn hình: Main Menu, Buy Menu, HUD trong trận, và Pause/Settings.
  3. Quan sát kỹ mọi dòng chữ: kiểm tra xem có ký tự lỗi ô vuông (tofu `□`), dấu tiếng Việt/tiếng Thái bị rớt dấu hoặc lệch vị trí, hay key thô chưa dịch (ví dụ `UI_BTN_PLAY`) không.
  4. Kiểm tra xem chuỗi dài (nhất là ở `VI`, `EN`, `Thai`) có bị tràn ra ngoài khung nút bấm, cắt mất chữ hoặc chồng lên thành phần khác không.
- **Expected Result:**
  - Cả 7/7 ngôn ngữ đổi giao diện tức thì, toàn bộ văn bản hiển thị đúng bộ chữ của ngôn ngữ đã chọn nhờ font subset đầy đủ.
  - Không có ô vuông thiếu glyph, không lộ raw translation key, không tràn khung hoặc cắt chữ gây mất nghĩa.
- **Pass Criteria:**
  - `7/7` ngôn ngữ hiển thị đúng `100%` ký tự (0 ô vuông, 0 raw key, 0 tràn khung nút) trên cả 4 màn hình kiểm tra.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S07-02: Lưu bền vững ngôn ngữ đã chọn qua các phiên khởi động

- **Preconditions:**
  - Game đang chạy bình thường ở ngôn ngữ mặc định.
- **Steps:**
  1. Đổi ngôn ngữ sang một ngôn ngữ khác ngôn ngữ mặc định (ví dụ chuyển sang `JP` hoặc `VI`).
  2. Bắt đầu 1 trận đấu để xác nhận HUD/Buy Menu dùng đúng ngôn ngữ mới.
  3. Thoát hẳn ứng dụng (Quit) và khởi chạy lại game từ đầu.
  4. Kiểm tra ngôn ngữ hiển thị ngay tại Main Menu sau khi mở lại.
- **Expected Result:**
  - Game tự động ghi nhớ ngôn ngữ người chơi đã chọn và khởi động lại đúng ngôn ngữ đó, không bị reset về mặc định.
- **Pass Criteria:**
  - Sau khi thoát và mở lại game, ngôn ngữ hiển thị trùng khớp `100%` với ngôn ngữ đã chọn ở bước 1.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S07-03: Luồng Quảng cáo Rewarded AdMob (Test Ad) — Nhận tiếp tế `+$1500` không treo/mất tiếng

- **Preconditions:**
  - Chạy bản build Debug (hoặc thiết bị test) nơi `AdManagerNode.use_test_ids()` trả về `true` (dùng Google Test ID / chế độ giả lập debug an toàn, không dùng quảng cáo thật).
  - Vào trận đấu và mở Buy Menu (hoặc đi tới màn hình Game Over).
- **Steps:**
  1. Ghi lại số tiền hiện tại `M0` trong Buy Menu.
  2. Bấm nút xem quảng cáo tiếp tế (Rewarded Ad để nhận `+$1500`).
  3. Quan sát quảng cáo test hiển thị (hoặc luồng giả lập trong debug editor), xem trọn vẹn cho đến khi đủ điều kiện nhận thưởng rồi bấm đóng quảng cáo.
  4. Kiểm tra số tiền mới `M1` ngay sau khi quay lại Buy Menu.
  5. Đóng Buy Menu, di chuyển, xoay camera và bắn thử để xác nhận input và âm thanh hoạt động bình thường.
  6. (Edge case) Nếu thiết bị có kết nối thật với Test Ad: thử đóng sớm quảng cáo trước khi hết thời gian thưởng (nếu được phép) và xác nhận KHÔNG bị cộng tiền nhầm và game không treo.
- **Expected Result:**
  - Quảng cáo test mở đúng luồng, không bị văng app (crash).
  - Khi xem xong và đóng quảng cáo: tiền tăng đúng `+$1500` (`M1 == M0 + 1500`), game quay lại mượt mà, không treo, không mất âm thanh, không kẹt input.
  - Khi hủy/đóng sớm hoặc mất mạng: không cộng thưởng nhầm, hiển thị thông báo trạng thái hợp lý và trả người chơi về game an toàn.
- **Pass Criteria:**
  - Xem hết Rewarded Test Ad cộng chính xác `+$1500` AND game phục hồi đầy đủ input + âm thanh sau khi đóng Ad AND hủy sớm/offline không gây crash hay cộng thưởng sai.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S07-04: Luồng Quảng cáo Interstitial AdMob — Chỉ hiện đúng điểm dừng tự nhiên & Tôn trọng giới hạn tần suất

- **Preconditions:**
  - Bản build Debug sử dụng Test ID (`ad_manager.gd`), theo quy tắc: không chèn giữa các hiệp đấu; chỉ xét hiện khi rời màn hình Game Over (Chơi lại / Về Menu); `INTERSTITIAL_SESSION_GRACE = 120s`, `INTERSTITIAL_MIN_INTERVAL = 180s`, `INTERSTITIAL_MAX_PER_SESSION = 6`.
- **Steps:**
  1. Bắt đầu phiên chơi mới, chơi qua 2–3 vòng liên tiếp trong trận (chuyển vòng bình thường). Xác nhận KHÔNG có quảng cáo Interstitial nào bất ngờ bật lên giữa các hiệp.
  2. Kết thúc 1 trận nhanh trong vòng `< 2 phút` đầu phiên (`< 120s`), bấm **Chơi lại** từ Game Over. Xác nhận không bị ép xem Interstitial trong thời gian ân hạn 2 phút đầu.
  3. Tiếp tục chơi qua mốc `> 2 phút` kể từ lúc mở app, hoàn thành trận và bấm **Chơi lại** hoặc **Về Menu** từ Game Over.
  4. Khi Interstitial Test Ad xuất hiện, bấm đóng quảng cáo và xác nhận game chuyển sang trận mới / Main Menu mượt mà, không mất tiếng hay kẹt màn hình.
- **Expected Result:**
  - Tuyệt đối không chèn quảng cáo giữa các vòng đấu đang chơi.
  - Không hiện Interstitial trong 120 giây đầu phiên và tôn trọng giãn cách `>= 180s` giữa 2 lần.
  - Đóng Interstitial Test Ad đưa người chơi về đúng đích (trận mới hoặc Main Menu) không crash/treo.
- **Pass Criteria:**
  - `0` lần Interstitial bật giữa hiệp đấu, tôn trọng grace period `120s` AND đóng Interstitial chuyển cảnh sạch không mất tiếng/treo.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S07-05: Kiểm tra Thông tin Phiên bản & Cấu hình Phát hành (`app_info.gd`, `project.godot`, `export_presets.cfg`)

- **Preconditions:**
  - Có quyền truy cập bản build và các tệp cấu hình nguồn (`project.godot`, `scripts/util/app_info.gd`, `scripts/autoload/ad_manager.gd`, `export_presets.cfg`).
- **Steps:**
  1. Kiểm tra thông tin phiên bản hiển thị trong game (Main Menu / About / Settings nếu có) khớp với `AppInfo.version()` (`1.0.0`) và tên game `Water Cat Dog`.
  2. Kiểm tra liên kết chính sách quyền riêng tư (`AppInfo.privacy_url()` -> `https://donutbitestudio.com/water-cat-dog/policy.html`) trong UI (nếu có nút Privacy) mở đúng URL hoặc không bị lỗi chuỗi rỗng.
  3. Đối chiếu `export_presets.cfg` và `project.godot`: xác nhận tên ứng dụng, version `1.0.0`, mã gói (package name / bundle identifier), quyền `NSUserTrackingUsageDescription` (iOS ATT) và cờ `FORCE_TEST_IDS = false` trong `ad_manager.gd` để bản Release tự dùng `PROD_IDS`.
  4. Xác nhận `PROD_IDS` trong `ad_manager.gd` là Ad Unit ID thật (không phải ID test `3940256099942544`) và `MAX_AD_CONTENT_RATING = "T"`.
- **Expected Result:**
  - Tên ứng dụng, phiên bản `1.0.0`, liên kết privacy nhất quán giữa `project.godot`, `app_info.gd`, `export_presets.cfg` và UI trong game.
  - Cấu hình AdMob sẵn sàng cho phát hành (`FORCE_TEST_IDS = false`, `PROD_IDS` không chứa ID test Google, `use_test_ids()` tự bật Test ID khi debug).
- **Pass Criteria:**
  - `100%` thông số phiên bản (`1.0.0`), tên app, privacy URL và cấu hình release AdMob (`FORCE_TEST_IDS == false`, `PROD_IDS` hợp lệ) khớp chính xác, không có placeholder/test ID lọt vào bản Release.
- **Actual Result:**
- **Pass/Fail:**
