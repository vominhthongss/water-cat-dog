# Đặc tả Yêu cầu Phần mềm (SRS) — CS Cat Dog

> **Tiêu chuẩn**: IEEE 29148:2018  
> **Phiên bản tài liệu**: 1.0.0  
> **Sản phẩm**: CS Cat Dog // Tactical Bot FPS (`v1.0.0`)  
> **Engine**: Godot 4.7.2 (`GL Compatibility`)  
> **Ngôn ngữ**: [English](../../en/01-requirements/srs.md) | Tiếng Việt

---

## 1. Giới thiệu

### 1.1 Mục đích
Tài liệu Đặc tả Yêu cầu Phần mềm (SRS) này định nghĩa đầy đủ các yêu cầu chức năng, yêu cầu phi chức năng, giao diện bên ngoài và ràng buộc thiết kế của **CS Cat Dog** — tựa game bắn súng góc nhìn thứ nhất (FPS) chiến thuật 3D đa nền tảng xây dựng trên Godot 4.7.2. Đây là chuẩn đối chiếu thống nhất cho đội ngũ phát triển, kiểm thử tự động (`tests/run_tests.gd`), phát hành và mở rộng tính năng về sau.

### 1.2 Phạm vi sản phẩm
CS Cat Dog mang lại trải nghiệm bắn súng chiến thuật ngoại tuyến (offline) cùng đồng minh và kẻ địch bot trên **6 bản đồ 3D có chủ đề riêng** và **2 chế độ chơi** (Đặt Bom và Đấu Đội), hỗ trợ quy mô lên đến **10v10**. Toàn bộ hình học 3D đấu trường, 10 mô hình vũ khí viewmodel, nhân vật (Chó Cảnh Sát CT & Mèo Ăn Cướp T), texture bề mặt, biểu tượng vũ khí trong Kho Vũ Khí và 22 hiệu ứng âm thanh cốt lõi đều được sinh thủ tục (procedural) lúc khởi động, kết hợp cùng 12 tệp giọng đọc thông báo theo phe dung lượng nhỏ.

Nền tảng mục tiêu:
- **Desktop**: macOS, Windows, Linux
- **Web**: HTML5 / WebGL (hỗ trợ cả Desktop Web và Mobile Web, tương thích static hosting không cần COOP/COEP header)
- **Mobile Native**: Android (Google Play `.aab`, API 24–36) và iOS (App Store `.ipa`, iOS 15.0+)

### 1.3 Thuật ngữ & Chữ viết tắt

| Thuật ngữ | Giải thích |
| --- | --- |
| **AABB** | Axis-Aligned Bounding Box — hộp bao căn trục dùng cho va chạm và kiểm tra tia xuyên vật cản không cấp phát bộ nhớ động. |
| **ATT / IDFA** | Apple App Tracking Transparency / Mã định danh quảng cáo trên iOS. |
| **CT / T** | Counter-Terrorist (*Chó Cảnh Sát*) và Terrorist (*Mèo Ăn Cướp*) — hai phe chơi được. |
| **C4** | Khối thuốc nổ đặt/gỡ trong chế độ Đặt Bom. |
| **GDPR / UMP** | Quy định bảo vệ dữ liệu châu Âu / Nền tảng xin đồng ý Google User Messaging Platform. |
| **HUD** | Giao diện hiển thị trong trận (Heads-Up Display) đặt trên `CanvasLayer`. |
| **LOS** | Line of Sight — tầm nhìn trực tiếp giữa các đơn vị chiến đấu. |
| **NFR** | Non-Functional Requirement — yêu cầu phi chức năng. |
| **VM** | ViewModel 3D góc nhìn thứ nhất gắn trước `Camera3D`. |

### 1.4 Tài liệu tham chiếu
- [Tài liệu Thiết kế Kiến trúc & Kỹ thuật (SDD)](../02-architecture-design/sdd.md)
- [Nhật ký Quyết định Kiến trúc (ADR)](../02-architecture-design/adr.md)
- [Tài liệu Tra cứu Dữ liệu Game](../04-reference/game-data-reference.md)
- [Tài liệu Tra cứu Điều khiển, Cấu hình & API](../04-reference/controls-config-api.md)
- [Sổ tay Phát hành & Vận hành](../05-operations-history/release-runbook.md)

---

## 2. Mô tả Tổng quan

### 2.1 Bối cảnh sản phẩm
CS Cat Dog là ứng dụng client độc lập, không phụ thuộc máy chủ trò chơi (zero backend). Toàn bộ mô phỏng vật lý, bot, dựng hình 3D, sinh tài nguyên thủ tục, tổng hợp âm thanh và lưu trữ cài đặt đều chạy cục bộ trên thiết bị. Tích hợp mạng bên ngoài duy nhất là **Google AdMob** (chỉ trên Android/iOS) thông qua plugin Poing Studios AdMob (`v5.1.0`) phục vụ quảng cáo thưởng tự nguyện (Rewarded), quảng cáo xen kẽ có kiểm soát tại Game Over (Interstitial) và quản lý đồng ý quyền riêng tư UMP/GDPR.

### 2.2 Nhóm người dùng mục tiêu

| Đối tượng | Nền tảng | Nhu cầu chính |
| --- | --- | --- |
| **Người chơi FPS Desktop** | macOS / Windows / Linux / Desktop Web | Ngắm chuột chính xác (Pointer Lock), kiểm soát độ giật/tản đạn, phím tắt vũ khí/lựu đạn đầy đủ, tốc độ khung hình mượt. |
| **Người chơi FPS Di động** | Android / iOS / Mobile Web | Tay cầm cảm ứng đa điểm mượt mà, tùy biến bố cục Joycon, giao diện tránh Dynamic Island / Home Indicator, chơi offline tức thì. |
| **Lập trình viên / Bảo trì** | Máy phát triển | Dễ đọc/mở rộng trên Godot 4.7.2, kiểm thử hồi quy headless nhanh, quy trình build đa nền tảng sạch. |

### 2.3 Môi trường vận hành
- **Định hướng ngang (Landscape Only)**: Độ phân giải chuẩn `1280×720`, chế độ giãn `canvas_items`, tỉ lệ `expand`, xoay màn hình di động `sensor_landscape` (`6`).
- **Trình kết xuất (Renderer)**: `GL Compatibility` đồng nhất trên Desktop, Mobile và WebGL nhằm tối đa độ tương thích GPU.
- **Lưu trữ cục bộ**: Lưu tại `user://settings.cfg` (không có tài khoản đám mây hay cơ sở dữ liệu máy chủ).

### 2.4 Ràng buộc Thiết kế & Triển khai
- **CON-01 (Cấm dùng `BoxMesh` thô cho Nhân vật & Vũ khí)**: Toàn bộ 10 viewmodel góc nhìn thứ nhất, vũ khí rơi trên sân và mô hình Bot phải dựng bằng lưới bo tròn/hữu cơ (`0` node `BoxMesh` thô).
- **CON-02 (Giao diện góc vuông sắc nét)**: Toàn bộ panel, nút bấm, thanh tiến trình và thanh trượt trong `GameUI` phải giữ `corner_radius = 0px` (`StyleBoxFlat`) để đảm bảo phong cách quân sự chiến thuật nhất quán.
- **CON-03 (Tương thích Static Web Hosting)**: Bản xuất Web phải tắt `thread_support` và loại bỏ `addons/` để chạy trực tiếp trên GitHub Pages hoặc static CDN mà không cần `COOP`/`COEP` header.
- **CON-04 (An toàn chính sách Quảng cáo)**: Loại bỏ hoàn toàn Banner. Bản Debug luôn tự động dùng `TEST_IDS` của Google; bản Release dùng `PROD_IDS` kèm kiểm duyệt UMP và giới hạn nội dung `MAX_AD_CONTENT_RATING = "T"`.
- **CON-05 (Một nguồn thông tin ứng dụng duy nhất)**: Mọi thông tin định danh (`name`, `version`, `developer`, `website`, `privacy_policy_path`, `support_email`) chỉ khai báo tại `project.godot` và đọc qua `AppInfo`.

---

## 3. Yêu cầu Chức năng (FR)

### 3.1 Vòng đời Trận đấu, Chế độ chơi & Phe phái
- **FR-01 (Trạng thái trận đấu)**: Hệ thống quản lý 4 pha rõ ràng: `TITLE`, `PLAYING`, `PAUSED`, và `GAMEOVER`.
- **FR-02 (Cấu trúc hiệp đấu)**: Mỗi trận gồm tối đa `5` hiệp (`MAX_ROUNDS = 5`). Đầu mỗi hiệp có `3.0s` đếm ngược xuất phát (`3 → 2 → 1 → LET'S GO!`), khóa di chuyển, bắn và gồng lựu đạn nhưng vẫn cho phép xoay camera và mở Kho Vũ Khí.
- **FR-03 (Chọn phe)**: Người chơi chọn giữa **Chó Cảnh Sát (`CT`)** (súng chính khởi đầu: `M4A1-S`) và **Mèo Ăn Cướp (`T`)** (súng chính khởi đầu: `AK-47`), đồng bộ ngoại hình nhân vật, tay/găng góc nhìn thứ nhất, bóng nhân vật và giọng đọc thông báo của từng phe.
- **FR-04 (Quy mô đội hình linh hoạt)**: Cho phép chọn quân số cân bằng tối đa **10v10** (`MAX_TEAM_SIZE = 10`, sinh tối đa 9 bot đồng minh + 10 bot địch = 19 bot).
- **FR-05 (Bản đồ & Chế độ)**: Cung cấp `6` bản đồ chia thành 2 chế độ:
  - **Đặt Bom (`BOMB`)**: *Khu Sa Mạc (Dust Sector)*, *Cảng Container (Cargo Dock)*, *Thành Cổ (Old Citadel)* (mỗi bản đồ có Site A & B).
  - **Đấu Đội (`TEAM_BATTLE`)**: *Tiền Đồn Tuyết (Snow Outpost)*, *Nhà Kho CQB (Killhouse Warehouse)*, *Lọc Dầu Đêm (Night Refinery)*.
- **FR-06 (Cơ chế Đặt / Gỡ Bom C4)**: Trên bản đồ `BOMB`, phe `T` có thể giữ để đặt C4 trong khu vực Site (`3.0s`), kích hoạt bộ đếm nổ `35.0s` kèm tiếng bíp tăng dần và xung đỏ trên Ra-đa. Phe `CT` trong bán kính `2.8m` giữ để gỡ bom (`4.0s`). Hiệp đấu kết thúc chuẩn xác khi gỡ bom thành công (CT thắng), bom nổ (T thắng) hoặc tiêu diệt toàn bộ đối phương (tôn trọng trạng thái C4 đã đặt).
- **FR-07 (Chế độ Quan sát & Qua hiệp)**: Khi người chơi bị hạ nhưng vẫn còn bot đồng minh sống sót, camera chuyển sang chế độ Quan sát đồng minh và cung cấp nút `QUA HIỆP` (`[SPACE]` / nút cảm ứng) giúp chuyển sang hiệp mới sạch sẽ, tuyệt đối không bị kẹt cò bắn tự động ở hiệp kế tiếp.

### 3.2 Kho Vũ khí, Đạn đạo & Chiến đấu
- **FR-08 (Kho 10 Vũ khí)**: Hỗ trợ 10 vũ khí thuộc 5 ô trang bị:
  - Ô 1 (Súng chính): `AK-47`, `M4A1-S`, `AWP`, `P90`, `Nova`
  - Ô 2 (Súng lục): `USP-S`, `Desert Eagle`
  - Ô 3 (Cận chiến): `Dao Karambit` (tăng `+15%` tốc chạy)
  - Ô 4/5 (Chiến thuật): `Lựu Đạn Nổ (HE)` (tối đa 2), `Lựu Đạn Choáng (Flashbang)` (tối đa 2)
- **FR-09 (Thời gian rút súng & Nạp đạn)**: Đổi hoặc mua súng kích hoạt thời gian rút súng `equip_time` riêng cùng hoạt ảnh nhấc súng/lên đạn và âm thanh tương ứng; chặn bắn và bật ống ngắm cho đến khi rút súng xong.
- **FR-10 (Đạn đạo & Xuyên vật cản)**: Tính toán hệ số vùng trúng (`HEAD`, `CHEST`, `LIMB`), suy giảm sát thương theo cự ly theo loại súng, suy giảm xuyên tường qua vật cản xuyên được (thùng gỗ, bao cát, thùng phuy) và hấp thụ sát thương của giáp/mũ.
- **FR-11 (Độ giật, Độ tản đạn động & Độ chính xác AWP)**:
  - Mỗi súng tuân theo mẫu giật (recoil pattern) xác định (`GameRules.get_recoil_for_shot`).
  - Độ tản đạn động biến thiên theo tốc độ ngang, trạng thái trên không, ngồi (`×0.72`), bật ống ngắm và độ nở tâm (`recoil_bloom`).
  - Đồng bộ `Camera3D` **trước** khi bắn tia đạn trong cùng tick vật lý để triệt tiêu độ trễ 1 frame khi vẩy tâm.
  - Khi ngắm AWP ở trạng thái đứng yên/ngồi trên mặt đất (`horiz_speed < 0.35 m/s`), tắt rung bước chạy và không cộng lệch giật trước phát bắn; ngay sau khi bắn tự động thoát ống ngắm, lên đạn chốt (bolt-cycle) rồi tự động mở lại ống ngắm.
- **FR-12 (Lựu đạn Giữ gồng lực & Ném xa)**: Giữ `G` / `F` (PC), giữ Chuột trái ở ô `4`/`5`, hoặc giữ nút `HE`/`Flash` trên cảm ứng để gồng lực trong `0.90s`, nội suy tốc độ ném (`14.5 → 31.5 m/s`), góc nâng (`3.2 → 6.2 m/s`) và thời gian nổ (HE `1.45s → 2.05s`; Flash `1.20s → 1.75s`). Đổi ô vũ khí hoặc bấm Chuột phải sẽ hủy gồng an toàn mà không mất lựu đạn.
- **FR-13 (Rơi súng & Nhặt đổi vũ khí)**: Khi Bot bị hạ, tắt ngay hitbox/tia laser, thả mô hình súng 3D của bot xuống mặt đất (kèm đạn) và xóa xác bot sau `0.25s`. Người chơi trong bán kính `2.6m` thấy gợi ý gọn ở góc dưới-trái (`[E]` trên PC / nút biểu tượng Đổi súng trên Mobile) để đổi vào đúng ô và thả súng cũ xuống đất.
- **FR-14 (Chuỗi Hạ gục & Ngôi sao 5 cánh)**: Các mạng hạ gục liên tiếp của người chơi trong cửa sổ `6.0s` (`MULTI_KILL_WINDOW`) thắp sáng từng cánh ngôi sao 5 cánh `KillBadgeControl` (mạng 1 im lặng không chữ; mạng 2 = `DOUBLE KILL`, 3 = `TRIPLE KILL`, 4 = `MULTI KILL`, 5 = `ULTRA KILL`, 6+ = `UNSTOPPABLE`) kèm giọng đọc thông báo của phe. Mạng hạ gục của bot đồng minh không làm tăng chuỗi của người chơi.

### 3.3 Kinh tế & Kho Vũ Khí
- **FR-15 (Quy tắc kinh tế)**: Khởi đầu mỗi trận với `$3,500` (cộng thêm thưởng QC trận sau nếu có, trần `$16,000`). Hạ địch thưởng theo từng vũ khí (từ `$100` AWP đến `$1,500` Dao Karambit); kết thúc hiệp thưởng `$3,250` nếu thắng hoặc `$1,900` nếu thua.
- **FR-16 (Kiểm tra mua sắm)**: Kho Vũ Khí (`B` hoặc nút `MUA`) kiểm tra đủ tiền, tránh mua trùng súng đang cầm, giới hạn lựu đạn (`2` quả mỗi loại) và nâng cấp Giáp Kevlar + Mũ (`$1,000` mua mới, `$350` sửa/bổ sung khi giáp `> 0`, chặn mua khi đã đầy).

### 3.4 Bot chiến thuật
- **FR-17 (Máy trạng thái bot)**: Bot chuyển đổi linh hoạt giữa `PATROL`, `INVESTIGATE`, `ENGAGE`, `TAKE_COVER`, `FLANK`, `RELOAD`, `BLINDED`, và `KO` dựa trên lượng máu, đạn, thời gian bị choáng, tầm nhìn LOS, trí nhớ tiếng bước chân, điểm nấp gần nhất, vai trò (`ENTRY`, `ANCHOR`, `SNIPER`) và độ khó (`RECRUIT`, `TACTICAL`, `ELITE`).
- **FR-18 (Trang bị & Phối hợp đội)**: Bot mang vũ khí đặc trưng theo phe (`M4A1-S`/`P90`/`AWP` cho CT; `AK-47`/`P90`/`AWP` cho T), nghe tiếng chạy trong bán kính `12.0m`, và tham gia giao tranh hai phe cũng như kiểm soát khu vực đặt bom.

### 3.5 Điều khiển, Giao diện & Tùy biến
- **FR-19 (Điều khiển Desktop & macOS)**: Hỗ trợ khóa chuột (Pointer Lock), xoay camera dự phòng bằng phím mũi tên, `WASD`, `Shift` đi nhẹ, `Ctrl`/`C` ngồi, `Space` nhảy, `LMB` bắn, `RMB` ngắm, `R` nạp đạn, `1`–`5` đổi súng, `G`/`F` lựu đạn, `E` nhặt súng/đặt-gỡ bom, `B` mua đồ, `M` tắt tiếng, `Esc`/`P` tạm dừng. Trên macOS, `Ctrl + Click` (bị hệ điều hành ánh xạ thành `MOUSE_BUTTON_RIGHT`) được nhận diện đúng là bắn, vẫn giữ `RMB` thuần để bật ống ngắm.
- **FR-20 (Cảm ứng Đa điểm & Trình chỉnh sửa bố cục Joycon)**: Hỗ trợ chế độ cảm ứng `auto` / `on` / `off` với tách vùng trái/phải tuyệt đối, theo dõi tọa độ từng `finger_id`, chặn sự kiện chuột giả lập từ trình duyệt di động, và **Trình tùy chỉnh bố cục Joycon trước trận (chỉ hiện trên Mobile/Touch)** cho phép kéo vị trí, chỉnh cỡ (`0.60×–1.60×`), chỉnh độ mờ (`0.25–1.00`), lưu, hủy hoặc khôi phục mặc định toàn bộ 10 nút cảm ứng.
- **FR-21 (Cài đặt Camera & Lưu trữ)**: Cho phép chỉnh độ nhạy camera (`0.25–3.00`) và nghịch đảo chuột X/Y tại cả Cài đặt ở Title lẫn Pause, tự động lưu vào `user://settings.cfg`.
- **FR-22 (Song ngữ linh hoạt)**: Chuyển đổi tức thời giữa Tiếng Việt (`vi`, mặc định) và Tiếng Anh (`en`) trên toàn bộ giao diện; tự động ẩn mọi ký hiệu phím tắt desktop (`[B]`, `[Esc]`, `[1]`–`[5]`, `[E]`, `RMB`) khi bật chế độ cảm ứng.

### 3.6 Quảng cáo & Quyền riêng tư
- **FR-23 (Quảng cáo Thưởng tự nguyện — Rewarded)**: Cung cấp nút `XEM QC · +$1500` trong Kho Vũ Khí (cộng tiền ngay) và `XEM QC · +$1500 TRẬN SAU` ở Game Over (tối đa 1 lần/trận, cộng vào trận tiếp theo).
- **FR-24 (Quảng cáo Xen kẽ có kiểm soát — Interstitial)**: Chỉ kích hoạt khi người chơi bấm **Chơi lại** hoặc **Menu chính** từ màn hình `GAMEOVER`, tuân thủ thời gian ân hạn đầu phiên `120s`, giãn cách tối thiểu `180s` và tối đa `6` lần/phiên.
- **FR-25 (Quyền riêng tư & Consent)**: Xin đồng ý UMP/GDPR trước khi khởi tạo AdMob SDK, hiển thị nút Chính sách bảo mật, hiển thị nút *Tùy chọn quảng cáo* khi `privacy_options_required() == true`, và tự động tắt âm thanh game trong lúc phát quảng cáo toàn màn hình.

---

## 4. Yêu cầu Phi chức năng (NFR)

| Mã | Nhóm | Yêu cầu cụ thể | Cách kiểm chứng |
| --- | --- | --- | --- |
| **NFR-01** | **Hiệu năng (Zero-Thrash)** | Không cấp phát heap trong `GameRules.intersect_segment_aabb()`; cache `StyleBoxFlat` trong `GameUI`; dirty-check `CrosshairControl` & `Killfeed`; giới hạn tần suất quét LOS (`0.08s`) & Cover (`0.30s`) của Bot; pool hóa tracer (`24`) và particle (`96` `MultiMesh` bỏ qua vòng lặp khi rỗng). | Test ổn định `_btn_style_cache` & rà soát mã nguồn. |
| **NFR-02** | **Dung lượng & Tính di động** | Không dùng gói mô hình 3D/texture bên ngoài; sinh thủ tục toàn bộ 3D, texture, icon và 22 WAV SFX trong bộ nhớ; chỉ đóng gói 12 clip giọng đọc nhỏ, 2 font TTF và bộ icon đã bake. | Kiểm tra repo & dung lượng bản xuất Web. |
| **NFR-03** | **Trải nghiệm Di động & Safe Area** | Mọi màn hình (Title, HUD, Buy Menu, Pause, Game Over, TouchControls) tự căn lề tránh vùng cắt màn hình (Dynamic Island & Home Indicator) trên cả hai chiều Landscape Left và Landscape Right. | Test tự động Safe Area trên cấu hình iPhone 15/16 Pro (`1560×720`) trong `tests/run_tests.gd`. |
| **NFR-04** | **Bền vững vòng đời ứng dụng** | Khi app bị đưa xuống nền hoặc mất tiêu điểm lúc đang bắn, tự động `PAUSED` và hủy gồng lựu đạn/input ảo; khi mất tiêu điểm lúc đang mở Kho Vũ Khí (để xem QC Rewarded), giữ nguyên trạng thái Kho Vũ Khí. | Test `NOTIFICATION_APPLICATION_PAUSED` / `FOCUS_OUT`. |
| **NFR-05** | **Khả năng kiểm thử tự động** | Toàn bộ toán học đạn đạo, logic bot, kinh tế, đa điểm cảm ứng, Safe Area iOS, 6 bản đồ, Đặt Bom, chuỗi hạ gục, UI góc vuông, Joycon Editor và cấu hình phát hành phải vượt qua kiểm thử headless (`344` assertions). | `Godot --headless --script res://tests/run_tests.gd` trả về mã thoát `0`. |
| **NFR-06** | **Bảo mật & Quyền riêng tư** | Game không gửi PII về máy chủ riêng; cài đặt lưu cục bộ ở `user://settings.cfg`; `export_presets.cfg` khai báo đầy đủ App Privacy (`PrivacyInfo.xcprivacy`) và `ITSAppUsesNonExemptEncryption=false`; không tồn tại tệp `.env` chứa bí mật. | Test cấu hình phát hành & kiểm duyệt Store. |

---

## 5. Ma trận Truy vết Yêu cầu

| Nhóm Yêu cầu | Module Mã nguồn chính | Kiểm thử Tự động (`tests/run_tests.gd`) |
| --- | --- | --- |
| **FR-01 – FR-07** (Trận đấu, Chế độ, 6 Map, Bom, Quan sát) | `FpsGameController.gd`, `MapData.gd`, `ArenaBuilder.gd` | Mục 5, 6, 7, 8, 11 |
| **FR-08 – FR-14** (Vũ khí, Đạn đạo, Lựu đạn, Nhặt súng, Chuỗi mạng) | `GameTypes.gd`, `GameRules.gd`, `FpsGameController.gd`, `KillBadgeControl.gd`, `ProceduralModels.gd` | `_test_ak47_headshots`..`_test_segment_aabb`, test AWP/Lựu đạn/Nhặt súng/Chuỗi mạng/Rút súng |
| **FR-15 – FR-16** (Kinh tế & Kho Vũ Khí) | `GameRules.gd`, `FpsGameController.gd`, `GameUI.gd`, `WeaponIcons.gd` | `_test_buy_economy`, `_test_weapon_icons`, test mua sắm trong trận |
| **FR-17 – FR-18** (bot) | `GameRules.gd`, `FpsGameController.gd`, `MapData.gd` | `_test_bot_utility_ai`, test sinh đội hình & đếm ngược |
| **FR-19 – FR-22** (Điều khiển, Joycon Editor, Cài đặt, Song ngữ) | `TouchControls.gd`, `GameUI.gd`, `Localization.gd`, `FpsGameController.gd` | `_test_localization_vi_en`, `_test_touch_joycon_math_and_controls`, macOS Ctrl+Click, Mục 2, 10, 12, 13 |
| **FR-23 – FR-25** (AdMob & Quyền riêng tư) | `ad_manager.gd`, `app_info.gd`, `GameUI.gd`, `TacticalAudio.gd` | `_test_admob_and_release_config`, test Rewarded & Interstitial |
