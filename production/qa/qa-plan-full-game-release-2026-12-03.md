# QA Test Plan: `feature: full-game-release`

- **Dự án:** Water Cat Dog // Tactical Bot FPS (`v1.0.0`, Godot 4)
- **Ngày lập:** `2026-12-03`
- **Phạm vi:** 7 hạng mục/hệ thống chính (`S01`–`S07`)
- **Cấu hình QA:** `qa.level: minimal` | `team.size: individual` | `review_mode: solo` | `automation: collaborative`
- **Smoke Check:** `UNKNOWN (no report found)` — chưa chạy `tests/run_tests.gd` trong chu kỳ này
- **Open Bugs in Scope:** `none on file`

---

## 1. Bảng phân loại Story (Story Classification Table)

| Story | Type | Automated Required | Manual Required | Gate / Evidence |
| :--- | :--- | :--- | :--- | :--- |
| **S01 — Core Combat, Ballistics & Economy** (`GameRules.gd`, `GameTypes.gd`, `FpsGameController.gd`) | Logic | WAIVED (`qa.level: minimal`; có sẵn `tests/run_tests.gd`) | Walk AC thủ công | Manual AC walk |
| **S02 — Bot Logic & Match Loop** (`GameRules.gd`, `FpsGameController.gd`) | Logic + Integration | WAIVED (`qa.level: minimal`; có sẵn `tests/run_tests.gd`) | Walk AC thủ công | Manual AC walk |
| **S03 — Maps, Collision & World Rendering** (`MapData.gd`, `ArenaBuilder.gd`, `ProceduralTextures.gd`) | Integration | WAIVED (`qa.level: minimal`; có sẵn `tests/run_tests.gd`, `tests/zfight_scan.gd`) | Walk AC thủ công | Manual AC walk |
| **S04 — Models & Bot Skins** (`ProceduralModels.gd`, `BotSkinSync.gd`, `assets/models/*.glb`) | Visual/Feel | — | Kiểm tra trực quan & cảm giác | **BLOCKING:** Retained screenshot trong `production/qa/evidence/s04-models-skins/` + Lead sign-off |
| **S05 — HUD, Menus & Touch Controls** (`GameUI.gd`, `TouchControls.gd`, `CrosshairControl.gd`, `RadarControl.gd`, `KillBadgeControl.gd`, `WeaponIcons.gd`, `UiFonts.gd`, `UiPalette.gd`) | UI | — | Kiểm tra UI/HUD & Touch mobile | **BLOCKING:** Retained screenshot mọi màn hình trong `production/qa/evidence/s05-ui-touch/` |
| **S06 — Tactical Audio & Voices** (`TacticalAudio.gd`, `assets/audio/voices/`) | Visual/Feel | — | Kiểm tra âm thanh & giọng nói | **BLOCKING:** Evidence trong `production/qa/evidence/s06-audio-voices/` + Lead sign-off |
| **S07 — Localization, AdMob & Release Config** (`Localization.gd`, `ad_manager.gd`, `app_info.gd`, `export_presets.cfg`, `store/`) | Config/Data + Integration | WAIVED (`qa.level: minimal`; có sẵn `tests/run_tests.gd`) | Walk AC thủ công | Manual AC walk |

---

## 2. Yêu cầu Automated Test (Automated Test Requirements)

- Ở mức `qa.level: minimal`, không yêu cầu viết thêm automated test file mới (`S01`, `S02`, `S03`, `S07` được đánh dấu **WAIVED** và chuyển sang walk acceptance criteria trong Manual QA).
- Bộ test headless có sẵn: `tests/run_tests.gd` (14 nhóm test) và `tests/zfight_scan.gd`. Khuyến nghị chạy trước Phase 6 để có báo cáo Smoke Check hợp lệ (nếu không, Phase 6 chỉ đạt tối đa `NOT ASSESSED`).

---

## 3. Phạm vi Manual QA (Manual QA Scope — 4 phiên, ~2.5 giờ)

1. **Phiên 1 (~45 phút) — S01 & S02 (Combat, Economy & Bot)**
   - Vũ khí (AK-47, AWP hip/scoped, USP-S): sát thương headshot (có/không mũ), wallbang AWP, recoil pattern, dynamic spread (đứng/chạy/ngồi).
   - Kinh tế mua đồ: kiểm tra đủ/thiếu tiền, trừ tiền chính xác, trang bị vũ khí sau khi mua.
   - Bot Logic & Match Loop: trạng thái `BLINDED`, `RELOAD`, `COVER`, hành vi theo archetype/difficulty, spawn/respawn, điều kiện kết thúc round/trận.
2. **Phiên 2 (~30 phút) — S03 & S04 (Maps, Collision & Models/Skins)**
   - Va chạm ngang AABB, raycast/segment AABB qua thùng gỗ/tường bê tông, ánh sáng bản đồ, không xuyên tường/kẹt nhân vật, không z-fighting.
   - Model mèo/chó (rifle/sniper), đồng bộ skin bot, animation/VFX ngắm bắn. Lưu ảnh chứng cứ vào `production/qa/evidence/s04-models-skins/`.
3. **Phiên 3 (~45 phút) — S05 & S06 (UI, Touch Controls & Audio)**
   - Toàn bộ màn hình UI/HUD: Main Menu, HUD, Radar, Crosshair, Kill Badge, Buy Menu, Pause/Settings, End Match, và Touch Controls/Joycon (không chồng lấn, phản hồi nhạy). Lưu ảnh chứng cứ vào `production/qa/evidence/s05-ui-touch/`.
   - Âm thanh súng, bước chân, tác chiến, giọng nói (voices), bật/tắt âm lượng, không rè/lỗi tiếng sau chuyển màn. Lưu xác nhận vào `production/qa/evidence/s06-audio-voices/`.
4. **Phiên 4 (~30 phút) — S07 (Localization, AdMob & Release Config)**
   - Chuyển đổi 7 ngôn ngữ (`VI`, `EN`, `JP`, `KR`, `SC`, `TC`, `Thai`): không thiếu ký tự (tofu/ô vuông), không tràn khung nút/HUD.
   - Luồng quảng cáo AdMob (test ad): hiển thị đúng thời điểm, đóng quảng cáo quay lại game không treo, không mất âm thanh/input.
   - Kiểm tra cấu hình phát hành (`export_presets.cfg`, `app_info.gd`, `store/`).

---

## 4. Ngoài phạm vi (Out of Scope)

- **Multiplayer / Network sync:** Game là Tactical Bot FPS offline, không có server multiplayer.
- **Performance profiling / Soak test dài hạn:** Thuộc `/perf-profile` và `/soak-test`.
- **App Store / Google Play compliance chi tiết:** Đã có báo cáo riêng tại `docs/app-store-audit-2026-12-02.md`.

---

## 5. Tiêu chí đầu vào (Entry Criteria)

1. Báo cáo Smoke Check `PASS` hoặc `PASS WITH WARNINGS` tồn tại tại `production/qa/smoke-*.md` *(hiện tại: **UNKNOWN — chưa có báo cáo**, đang tiếp tục với cảnh báo)*.
2. Build ổn định, khởi chạy `scenes/Main.tscn` không crash.
3. Toàn bộ 7 hệ thống trong scope (`feature: full-game-release`) có mã nguồn sẵn sàng kiểm thử (trạng thái tương đương In Review / Complete).

---

## 6. Tiêu chí kết thúc (Exit Criteria)

- Tất cả 7 hạng mục (`S01`–`S07`) đã được thực thi Manual QA và ghi nhận kết quả rõ ràng (`PASS`, `PASS WITH NOTES`, `FAIL`, hoặc `BLOCKED`).
- Mọi mục `FAIL` đều đã có bug report chuẩn tại `production/qa/bugs/BUG-NNNN.md`.
- Các hạng mục UI & Visual/Feel (`S04`, `S05`, `S06`) có ảnh chứng cứ trong `production/qa/evidence/` (hoặc ghi nhận rõ thiếu evidence nếu chưa lưu).
- `qa-lead` hoàn tất **QA Sign-Off Report** (Phase 6).
