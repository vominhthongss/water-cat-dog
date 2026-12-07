# Test Cases: S02 — Bot Logic & Match Loop

- **Story:** S02 — Bot Logic & Match Loop (`GameRules.gd`, `FpsGameController.gd`)
- **Story Type:** Logic + Integration
- **Evidence/Output Location:** `production/qa/test-cases/s02-bot-logic-match-loop-cases.md` (Manual AC Walk log; hỗ trợ bổ sung bởi `tests/run_tests.gd`)
- **Gate Level:** WAIVED — Manual AC Walk (`qa.level: minimal`)

---

## TC-S02-01: Trạng thái bot `BLINDED` khi trúng Flashbang

- **Preconditions:**
  - Vào trận đấu chế độ `TEAM_BATTLE` hoặc `BOMB` với bot địch đang hoạt động.
  - Người chơi mua/trang bị `flashbang`.
- **Steps:**
  1. Tiếp cận một bot địch đang ở trạng thái tuần tra (`PATROL`) hoặc giao tranh (`ENGAGE`).
  2. Ném `flashbang` nổ ngay trước mặt tầm nhìn của bot địch.
  3. Quan sát hành vi bắn trả và di chuyển của bot trong 2–4 giây ngay sau khi lựu đạn nổ.
  4. Chờ thêm vài giây cho đến khi hiệu ứng mù hết và quan sát bot quay lại giao tranh.
- **Expected Result:**
  - Khi trúng flashbang trong tầm nhìn, bot chuyển sang trạng thái `BLINDED`: ngừng bắn chính xác vào người chơi (không aim-lock xuyên mù), di chuyển loạng choạng hoặc mất khả năng nhắm chuẩn trong thời gian bị mù.
  - Sau khi hết thời gian mù, bot tự phục hồi về trạng thái bình thường (`ENGAGE`/`PATROL`) và không bị đơ vĩnh viễn.
- **Pass Criteria:**
  - Bot ngừng nhắm bắn chính xác trong suốt khoảng thời gian bị mù AND tự phục hồi hoạt động bình thường sau khi hết hiệu ứng (không kẹt trạng thái `BLINDED`).
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S02-02: Trạng thái bot `RELOAD` và `TAKE_COVER` khi giao tranh

- **Preconditions:**
  - Vào trận đấu tại bản đồ có nhiều vật cản/góc nấp (`dust_sector` hoặc `cargo_dock`), chọn độ khó `TACTICAL` hoặc `ELITE`.
- **Steps:**
  1. Giao tranh với 1 bot địch ở tầm trung, cấu rỉa máu bot xuống dưới 50% nhưng chưa hạ gục ngay.
  2. Quan sát xem bot có chủ động di chuyển lùi/né sang sau thùng hoặc góc tường (`TAKE_COVER`) hay không.
  3. Tiếp tục dụ bot bắn liên tục cho đến khi hết băng đạn.
  4. Quan sát hành vi của bot trong lúc nạp đạn (`RELOAD`): bot ngừng xả đạn trong thời gian reload, có xu hướng lùi/che chắn rồi mới bắn tiếp.
- **Expected Result:**
  - Bot không đứng im chịu đạn khi bị mất máu đáng kể mà có phản ứng tìm vật cản (`TAKE_COVER`) hoặc đổi góc.
  - Khi hết đạn, bot chuyển sang `RELOAD`, ngừng bắn đúng thời lượng nạp đạn rồi mới tiếp tục `ENGAGE`, không bắn liên tục vô hạn không cần nạp đạn.
- **Pass Criteria:**
  - Quan sát thấy rõ cả 2 hành vi: bot né/tìm chỗ nấp khi giao tranh bị thương AND có khoảng nghỉ nạp đạn rõ ràng trước khi bắn loạt kế tiếp.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S02-03: Khác biệt hành vi Bot theo Độ khó (`RECRUIT` / `TACTICAL` / `ELITE`) và Archetype (`ENTRY` / `ANCHOR` / `SNIPER`)

- **Preconditions:**
  - Có thể chọn độ khó bot từ Main Menu / Settings trước khi vào trận.
- **Steps:**
  1. Tạo trận đấu ở độ khó `RECRUIT`, chơi 2 vòng và ghi nhận tốc độ phản xạ, độ chính xác và mức độ hung hãn của bot.
  2. Quay lại menu, đổi độ khó sang `ELITE`, chơi 2 vòng trên cùng bản đồ và so sánh phản xạ, độ chính xác và nhịp đẩy của bot.
  3. Trong trận, quan sát hành vi của bot cầm súng bắn tỉa (`SNIPER`) so với bot cầm súng trường/SMG (`ENTRY`/`ANCHOR`).
- **Expected Result:**
  - Bot `ELITE` phản xạ nhanh hơn, bắn chính xác hơn và gây áp lực rõ rệt hơn so với `RECRUIT`.
  - Bot `SNIPER` có xu hướng giữ góc xa/giữ tầm nhìn dài thay vì lao sát mặt như `ENTRY`, trong khi `ANCHOR` giữ khu vực phòng thủ/site.
- **Pass Criteria:**
  - Độ khó `ELITE` khó hơn rõ rệt so với `RECRUIT` về thời gian phản ứng/độ chính xác AND bot `SNIPER` giữ cự ly xa khác biệt với bot xông pha (`ENTRY`).
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S02-04: Spawn và Respawn đúng vị trí hợp lệ (không kẹt vật cản, không rơi khỏi map)

- **Preconditions:**
  - Kiểm tra trên ít nhất 3 bản đồ khác nhau trong danh sách (`dust_sector`, `cargo_dock`, `killhouse` hoặc `owner_house`).
- **Steps:**
  1. Bắt đầu trận đấu mới, kiểm tra vị trí spawn của người chơi và toàn bộ bot đồng đội/địch (qua tầm nhìn và Radar).
  2. Chơi hết ít nhất 3 vòng liên tiếp (bao gồm vòng người chơi sống sót và vòng người chơi bị hạ gục).
  3. Tại mỗi lần spawn/respawn đầu vòng, thử di chuyển ngay theo cả 4 hướng (`W/A/S/D` hoặc Joycon) và kiểm tra vị trí các bot trên Radar trong 5 giây đầu.
- **Expected Result:**
  - Người chơi và mọi bot đều spawn đúng khu vực đội (CT/T), chân chạm sàn, không bị kẹt trong thùng/tường, không rơi xuyên sàn khỏi bản đồ.
  - Bot rời khỏi điểm spawn suôn sẻ trong vài giây đầu, không có bot bị kẹt cứng tại chỗ spawn.
- **Pass Criteria:**
  - `0` trường hợp người chơi hoặc bot bị kẹt trong vật cản / rơi khỏi map trong suốt 3 vòng trên cả 3 bản đồ đã kiểm tra.
- **Actual Result:**
- **Pass/Fail:**

---

## TC-S02-05: Vòng lặp trận đấu hoàn chỉnh & Điều kiện kết thúc trận (Game Over / Chơi lại / Về Menu)

- **Preconditions:**
  - Khởi chạy một trận đấu hoàn chỉnh từ Main Menu (chế độ `TEAM_BATTLE`, `BOMB`, hoặc `BOSS`).
- **Steps:**
  1. Chơi liên tục cho đến khi một bên đạt đủ điểm thắng trận (hoặc hạ Boss trong chế độ `BOSS`).
  2. Xác nhận màn hình kết thúc trận (`GamePhase.GAMEOVER`) xuất hiện với đầy đủ tỉ số, trạng thái Thắng/Thua và thống kê trận.
  3. Chọn **Chơi lại (Play Again)** từ màn hình Game Over.
  4. Kiểm tra xem điểm số 2 đội, số vòng, máu, đạn và trạng thái bot có được reset sạch về trận mới hay không.
  5. Hoàn thành (hoặc Pause) và chọn **Về Menu chính (Main Menu)**, kiểm tra game quay về `GamePhase.TITLE` không lỗi.
- **Expected Result:**
  - Trận đấu kết thúc đúng điều kiện thắng/thua, chuyển sang màn hình `GAMEOVER` mượt mà, không bị kẹt vòng lặp vô hạn.
  - Chọn **Chơi lại** khởi tạo trận mới sạch (`0-0`, bot sống lại đầy đủ, không giữ điểm/trạng thái thừa của trận cũ).
  - Chọn **Về Menu chính** đưa về màn hình chính sạch sẽ, có thể tạo trận mới bình thường.
- **Pass Criteria:**
  - Màn hình Game Over hiển thị đúng tỉ số AND **Chơi lại** reset toàn bộ trạng thái về `0-0` sạch AND **Về Menu chính** không crash hay đóng băng game.
- **Actual Result:**
- **Pass/Fail:**
