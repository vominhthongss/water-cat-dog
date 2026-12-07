# Tài liệu Thiết kế Kiến trúc & Kỹ thuật (SDD) — CS Cat Dog

> **Tiêu chuẩn**: arc42 & IEEE 1016  
> **Phiên bản tài liệu**: 1.0.0  
> **Engine**: Godot 4.7.2 (`GL Compatibility`)  
> **Ngôn ngữ**: [English](../../en/02-architecture-design/sdd.md) | Tiếng Việt

---

## 1. Giới thiệu & Mục tiêu Kiến trúc

CS Cat Dog được thiết kế theo mô hình **ứng dụng FPS 3D một scene duy nhất (`Main.tscn`), hướng dữ liệu và sinh tài nguyên thủ tục** trên Godot 4.7.2. Kiến trúc xoay quanh 5 mục tiêu chất lượng cốt lõi:

1. **Sinh tài nguyên thủ tục gần như hoàn toàn**: Toàn bộ 6 đấu trường 3D, mô hình súng/nhân vật bo tròn, texture bề mặt, thumbnail vũ khí SVG và 22 hiệu ứng âm thanh cốt lõi được sinh bằng mã lúc khởi chạy, giúp gói build Web/Mobile cực nhẹ và không lệ thuộc asset bản quyền ngoài.
2. **Tách biệt hoàn toàn miền nghiệp vụ thuần (Pure Domain)**: Các lớp `RefCounted` (`GameTypes`, `GameRules`, `MapData`, `Localization`) không gắn vào SceneTree, cho phép kiểm thử đơn vị headless siêu tốc.
3. **Vận hành Zero-Thrash ở 60 Hz**: Tái sử dụng pool đối tượng, cache mesh/material, cache `StyleBoxFlat`, kiểm tra bẩn (dirty-check) trên UI và toán học va chạm AABB không cấp phát động loại bỏ giật khung hình trong các phiên chơi dài.
4. **Cách ly Input đa nền tảng**: Hỗ trợ đồng thời Desktop Pointer Lock, ánh xạ `Ctrl+Click` trên macOS, cảm ứng đa điểm Mobile Native và Mobile Web mà không xung đột sự kiện.
5. **Tích hợp Quảng cáo nạp động an toàn**: Lớp bọc AdMob tìm nạp class plugin động lúc chạy trên Android/iOS, đảm bảo bản Web (loại bỏ `addons/`) và bản Desktop biên dịch sạch không lỗi.

---

## 2. Ngữ cảnh Hệ thống (System Context)

```mermaid
flowchart LR
    Player["Người chơi\n(Desktop / Web / Android / iOS)"]
    App["CS Cat Dog Client\n(Godot 4.7.2 · Main.tscn)"]
    LocalFS["Lưu trữ Cục bộ\n(user://settings.cfg)"]
    AdMob["Google AdMob & UMP SDK\n(Chỉ trên Android / iOS)"]
    WebPolicy["Website Tĩnh\n(Privacy Policy & app-ads.txt)"]

    Player -- "Bàn phím/Chuột hoặc Cảm ứng đa điểm" --> App
    App -- "Hình ảnh 3D GL/WebGL + Âm thanh thủ tục & Giọng đọc" --> Player
    App <--> LocalFS
    App <-- "Consent (UMP/GDPR/ATT) & Rewarded/Interstitial" --> AdMob
    App -- "OS.shell_open(privacy_url)" --> WebPolicy
```

---

## 3. Kiến trúc Phân lớp (Building Block View)

```mermaid
flowchart TD
    subgraph Autoloads["Autoload Singletons"]
        Audio["TacticalAudioManager\nscripts/audio/TacticalAudio.gd"]
        Ads["AdManagerNode\nscripts/autoload/ad_manager.gd"]
    end

    subgraph Core["Lớp Nghiệp vụ Thuần (RefCounted)"]
        Types["GameTypes\nEnums & Thông số 10 Vũ khí"]
        Rules["GameRules\nĐạn đạo / Spread / AABB / Bot Logic"]
        Map["MapData\n6 Bản đồ / Spawns / Cover / Bomb Sites"]
        Loc["Localization\nSong ngữ VI/EN & user://settings.cfg"]
        Info["AppInfo\nĐọc metadata duy nhất từ project.godot"]
    end

    subgraph World["Sinh Thế giới & Mô hình 3D Thủ tục"]
        Tex["ProceduralTextures\nSandstone / Concrete / Wood / Metal / Decals"]
        Arena["ArenaBuilder\n6 Đấu trường + Bầu trời/Nắng + Công trình điểm nhấn"]
        Models["ProceduralModels\nCache Mesh, VM 2 tay, Rig Chó/Mèo, C4, Súng rơi"]
    end

    subgraph Controller["Bộ điều khiển Mô phỏng (scenes/Main.tscn)"]
        FPS["FpsGameController\nVòng lặp 60Hz / Đạn đạo / Bom C4 / Bot / Pools"]
    end

    subgraph UI["Lớp Giao diện & Cảm ứng (CanvasLayer)"]
        GameUI["GameUI\nTitle / HUD / Mua đồ / Cài đặt / Pause / GameOver / Sửa Joycon"]
        Crosshair["CrosshairControl\nTâm động / Ống ngắm AWP / Thanh gồng / Chói & Máu"]
        Radar["RadarControl\nCache Map tĩnh + Site + C4 + Blips Đồng minh/Địch"]
        KillBadge["KillBadgeControl\nNgôi sao 5 cánh & Banner Multi-Kill"]
        Touch["TouchControls\nJoycon đa điểm + Biểu tượng Vector + Safe Area + Edit Mode"]
        Icons["WeaponIcons\nCache SVG -> ImageTexture"]
    end

    Types --> Rules
    Map --> FPS
    Rules --> FPS
    Tex --> Arena --> FPS
    Models --> FPS
    FPS --> Audio
    FPS -- "hud_updated / phase_changed" --> GameUI
    GameUI --> Crosshair
    GameUI --> Radar
    GameUI --> KillBadge
    GameUI --> Touch
    GameUI --> Icons
    GameUI --> Ads
    GameUI --> Info
    Touch -- "Signals: move / look / fire / charge / pickup / bomb" --> FPS
    Loc --> GameUI
    Loc --> FPS
    Loc --> Touch
```

### Danh mục trách nhiệm từng module

| Lớp | Tệp mã nguồn | Trách nhiệm chính |
| --- | --- | --- |
| **Scene gốc** | `scenes/Main.tscn` | Scene tối giản gắn node gốc `Main` (`FpsGameController`) và node con `GameUI` (`CanvasLayer`). |
| **Core** | `scripts/core/GameTypes.gd` | Khai báo enum (`GamePhase`, `Team`, `MapMode`, `BombState`, `WeaponCategory`, `BotDifficulty`, `BotArchetype`, `BotAIState`, `HitRegion`) và thông số 10 vũ khí. |
| **Core** | `scripts/core/GameRules.gd` | Công thức sát thương đạn đạo/xuyên tường/giáp, mẫu độ giật, độ tản đạn động, kiểm tra mua đồ, va chạm ngang/sàn AABB, kiểm tra đoạn-AABB zero-allocation, máy trạng thái bot và thông số độ khó. |
| **Core** | `scripts/core/MapData.gd` | Danh mục 6 bản đồ (`dust_sector`, `cargo_dock`, `old_citadel`, `snow_outpost`, `killhouse`, `night_refinery`), vật cản, điểm nấp, 10 điểm spawn CT & 10 T cho mỗi map, tọa độ Site A/B, lộ trình tuần tra và bảng màu môi trường. |
| **Core** | `scripts/core/Localization.gd` | Từ điển song ngữ `vi`/`en` và lưu cấu hình `ConfigFile` (`user://settings.cfg`) cho ngôn ngữ, chế độ cảm ứng, độ nhạy camera, nghịch đảo X/Y và bố cục Joycon tùy chỉnh. |
| **Util** | `scripts/util/app_info.gd` | Đọc thông tin nhận diện ứng dụng (`name`, `short_name`, `version`, `developer`, `website`, `support_email`, `privacy_url`) từ `project.godot`. |
| **World** | `scripts/world/ProceduralTextures.gd` | Sinh tất định texture `128×128` matte (đá sa thạch, bê tông, thùng gỗ, thép container) và decal Site A/B `64×64` (seed `42017`). |
| **World** | `scripts/world/ArenaBuilder.gd` | Dựng đấu trường 3D theo chủ đề, `ProceduralSkyMaterial` + ánh sáng mặt trời đổ bóng, tường biên, đá môi trường (`MultiMesh`), decal khu đặt bom và công trình đặc trưng cho từng bản đồ. |
| **Models** | `scripts/models/ProceduralModels.gd` | Dựng và cache lưới bo tròn (rounded box, spline tube, organic loft, capsule/cylinder/sphere/torus — `0` `BoxMesh` thô) cho 10 viewmodel 2 tay 5 ngón, rig Chó Cảnh Sát CT / Mèo Ăn Cướp T, bóng nhân vật `SHADOWS_ONLY`, bom C4, lựu đạn và vũ khí rơi trên đất. |
| **Controller** | `scripts/game/FpsGameController.gd` | Vòng lặp mô phỏng 60 Hz: đếm ngược 3s, vật lý di chuyển, đồng bộ camera trước khi bắn, chu trình lên đạn & tự ngắm lại AWP, gồng ném lựu đạn, đặt/gỡ C4, bot, dọn xác & nhặt đổi súng, chế độ quan sát, pool tracer/particle và phát snapshot HUD. |
| **UI** | `scripts/ui/GameUI.gd` | Điều phối giao diện góc vuông `0px`: Title, Cài đặt, HUD chiến đấu, Kho Vũ Khí, Pause, Game Over, Trình chỉnh sửa Joycon trước trận, Toast và căn lề Safe Area. |
| **UI** | `scripts/ui/TouchControls.gd` | Lớp cảm ứng đa điểm tách vùng trái/phải, tính delta từng ngón tay, vẽ nút vector, theo dõi Safe Area (bắt cả xoay ngang 180°), và chế độ kéo/chỉnh cỡ/độ mờ tương tác. |
| **UI** | `scripts/ui/CrosshairControl.gd` | Lớp vẽ có dirty-check cho tâm ngắm động màu ngọc, ống ngắm AWP, hitmarker X, thanh lực gồng lựu đạn, viền sát thương và hiệu ứng chói trắng Flashbang. |
| **UI** | `scripts/ui/RadarControl.gd` | Ra-đa `132×132` cache sẵn khối bản đồ tĩnh, vùng đặt bom, xung C4 đỏ, chấm đồng minh/địch/bị choáng và mũi tên hướng nhìn người chơi. |
| **UI** | `scripts/ui/KillBadgeControl.gd` | Biểu tượng ngôi sao 5 cánh ánh kim có hoạt ảnh bật nảy và chữ thông báo chuỗi hạ gục (`DOUBLE KILL` → `UNSTOPPABLE`). |
| **UI** | `scripts/ui/WeaponIcons.gd` | Cache thumbnail chuyển từ SVG thủ tục sang `ImageTexture` cho cả 10 vũ khí và Giáp+Mũ. |
| **Autoload** | `scripts/audio/TacticalAudio.gd` | Tổng hợp sẵn 22 `AudioStreamWAV` (`22.050 Hz`, 16-bit mono) phát qua pool 16 `AudioStreamPlayer`, kèm 1 `VoiceAnnouncerPlayer` riêng nạp 12 clip giọng đọc theo phe (`assets/audio/voices/`). |
| **Autoload** | `scripts/autoload/ad_manager.gd` | Nạp động Poing Studios AdMob `v5.1.0`, chạy UMP/GDPR consent, kiểm soát tần suất Interstitial tại Game Over, giả lập thưởng ở Debug off-mobile và tự tắt âm thanh khi phát quảng cáo. |

---

## 4. Góc nhìn Vận hành (Runtime View)

### 4.1 Vòng lặp Vật lý 60 Hz & Luồng cập nhật HUD

```mermaid
sequenceDiagram
    participant Engine as Godot _physics_process(dt)
    participant FPS as FpsGameController
    participant Rules as GameRules
    participant Audio as TacticalAudioManager
    participant UI as GameUI

    Engine->>FPS: step_simulation(min(dt, 0.05))
    alt Đang đếm ngược xuất phát (> 0s)
        FPS->>FPS: Giảm đồng hồ (3->2->1), chỉ cho phép xoay camera
        FPS->>Audio: play_countdown_tick() / play_lets_go(team)
    else Đang giao tranh
        FPS->>FPS: _update_player(dt) -> di chuyển + va chạm AABB
        FPS->>FPS: Đồng bộ Camera3D TRƯỚC khi kiểm tra bắn
        FPS->>Rules: compute_dynamic_spread() & calculate_ballistic_damage()
        FPS->>Audio: play_gunshot() / play_hitmarker() / play_multikill()
        FPS->>FPS: _update_bots(dt) (giới hạn tần suất LOS/Cover)
        FPS->>FPS: _update_grenades(dt), _update_bomb(dt), _update_dropped_weapons(dt)
    end
    FPS->>FPS: _update_effects(dt) (tracer, MultiMesh particle, timer)
    FPS->>UI: hud_updated(snapshot) (~20Hz + tức thì khi có sự kiện)
    UI->>UI: Cập nhật dirty-check HUD, Crosshair, Radar, KillBadge, TouchControls
```

### 4.2 Đồng bộ Đạn đạo & Độ chính xác AWP
1. Trong `_update_player()`, tọa độ nhân vật, chiều cao mắt (`1.62m` đứng / `1.12m` ngồi) và góc xoay của `Camera3D` được cập nhật **trước** khi gọi `_try_fire_weapon()`, triệt tiêu độ trễ 1 frame khi vẩy tâm (flick shot).
2. Tia đạn luôn xuất phát từ `camera.global_position` dọc theo hướng `-camera.global_transform.basis.z`.
3. Độ giật `kick` chỉ cộng vào camera **sau** khi phát bắn hoàn tất; viên đầu tiên (`shot_idx == 0`) và phát bắn AWP đang ngắm không bị lệch tâm trước khi nổ súng.
4. Khi `is_scoped == true`, rung bước chạy (`bob_y`) bị tắt (`0.0`). Ngay sau phát bắn AWP, `is_scoped` tắt về `false`, đặt `_awp_rescope_pending = true`, chạy hoạt ảnh & tiếng kéo chốt, và tự động mở lại ống ngắm khi `_awp_bolt_timer` về `0`.

### 4.3 Máy trạng thái Lựu đạn Giữ gồng lực
- **Trạng thái**: Rảnh → Đang gồng (`_grenade_charging = true`, `_grenade_charge_ratio` tăng tuyến tính `0.0 → 1.0` trong `0.90s`) → Thả ném (sinh vật thể nảy tường) hoặc Hủy (đổi slot, chuột phải, Pause hoặc ẩn ứng dụng).
- **Vật lý**:
  - Vận tốc ban đầu: nội suy `14.5 → 31.5 m/s` cộng `35%` vận tốc ngang của người chơi.
  - Góc nâng: nội suy `3.2 → 6.2 m/s`.
  - Thời gian nổ tự giãn: HE `1.45s → 2.05s`; Flashbang `1.20s → 1.75s`.
- **Phản hồi trực quan**: `CrosshairControl` vẽ thanh lực ngay dưới tâm ngắm; `TouchControls` vẽ vòng cung lực quanh nút lựu đạn đang giữ.

### 4.4 Vòng đời Bot bị hạ, Dọn xác & Nhặt đổi súng
1. Khi Bot cạn máu, `_handle_bot_eliminated()` tắt ngay toàn bộ hitbox `Area3D` (`_disable_bot_hitboxes`) và ẩn tia laser.
2. `_spawn_dropped_weapon()` tạo mô hình súng 3D bo tròn tại vị trí rơi kèm tối thiểu 50% băng đạn + 50% đạn dự trữ và vòng nhận diện trên sàn.
3. Sau `0.25s` hoạt ảnh ngã (`ko_timer`), giải phóng toàn bộ node xác bot (`queue_free()`) kèm hiệu ứng bụi — chỉ để lại khẩu súng trên sân.
4. `_update_dropped_weapons()` quét súng trong bán kính `2.6m` (ưu tiên khẩu gần hướng nhìn). Bấm `E` (hoặc nút Đổi súng cảm ứng) sẽ thay vào đúng slot (`1` hoặc `2`), thả súng cũ kèm lượng đạn hiện có và kích hoạt hoạt ảnh rút súng mới.

### 4.5 Tách vùng Đa điểm & Tùy chỉnh Bố cục Joycon
- **Sở hữu ngón tay nghiêm ngặt**: Nửa trái (`x < 48%`, `y >= 24%`) chỉ gắn `_move_finger`; nửa phải (`x >= 48%`) gắn `_look_finger` và cụm nút tác chiến. Ngón chạm phụ không bao giờ cướp quyền điều khiển.
- **Tính Delta thủ công theo từng `finger_id`**: Xoay camera tính bằng `event.position - _finger_last_pos[index]` thay vì tin vào `event.relative` (dễ nhảy vọt trên trình duyệt di động), giới hạn bởi `MAX_LOOK_STEP_PX = 180.0` và chuẩn hóa theo chiều cao viewport (`720.0 / vp_h`).
- **Chặn chuột giả lập**: Khi `_touch_controls_enabled == true`, `FpsGameController._unhandled_input()` bỏ qua toàn bộ sự kiện chuột ảo do trình duyệt di động phát sinh.
- **Trình chỉnh sửa trước trận**: Ở pha `TITLE` trên thiết bị cảm ứng, người chơi kéo vị trí, chỉnh cỡ (`0.60–1.60`) và độ mờ (`0.25–1.00`) cho cả 10 nút; tọa độ lưu chuẩn hóa `[0.0, 1.0]` trong vùng Safe Area tại `user://settings.cfg` (`[touch_layout]`).

---

## 5. Kiến trúc Hiệu năng & Quản lý Bộ nhớ

| Điểm nghẽn Runtime | Giải pháp Kiến trúc |
| --- | --- |
| Cấp phát ~400+ `StyleBoxFlat`/giây trong HUD | Cache `_btn_style_cache` theo bộ khóa màu/viền + dirty-check cho từng nút trong `GameUI`. |
| Tạo/hủy node Killfeed 20 lần/giây | Theo dõi `_killfeed_version` + ngôn ngữ; chỉ dựng lại danh sách khi có mạng mới hoặc đổi ngôn ngữ. |
| Vẽ lại modal đang ẩn, Crosshair và Radar dư thừa | Chỉ cập nhật thống kê Pause/GameOver khi hiển thị; dirty-check epsilon trong `CrosshairControl`; cache sẵn `Rect2` bản đồ tĩnh trong `RadarControl`. |
| Cấp phát ~50k–150k `Array`/giây khi xét va chạm tia-AABB | Trải phẳng (unroll) 3 trục X/Y/Z bằng biến `float` cục bộ trong `GameRules.intersect_segment_aabb()` (**0 heap allocation**). |
| Quét LOS & Cover 60Hz trên tối đa 19 Bot | Giảm tần suất LOS mỗi `0.08s` (~12.5 Hz) và quét `COVER_SPOTS` mỗi `0.30s` theo từng bot. |
| Tạo mới Mesh/Material GPU mỗi hiệp & mỗi lần ném lựu đạn | Cache tĩnh primitive/material trong `ProceduralModels` + dùng chung mesh/material tia laser cho Bot. |
| Duyệt 96 hạt particle khi không có hiệu ứng | Đếm `_active_particle_count` và bỏ qua toàn bộ vòng lặp cập nhật `MultiMesh` khi bằng `0`. |
| Rò rỉ mảng listener `_keep_alive` trong `AdManagerNode` | Thay bằng biến tham chiếu theo vòng đời từng loại quảng cáo, gán `null` ngay khi tải xong hoặc đóng QC. |

---

## 6. Góc nhìn Triển khai (Deployment View)

| Nền tảng | Preset (`export_presets.cfg`) | Đầu ra | Đặc điểm đóng gói chính |
| --- | --- | --- | --- |
| **Web (HTML5/WebGL)** | `Web` | `build/web/index.html` | Loại bỏ `addons/`, `tests/`, `tools/`, `store/`, `docs/`; tắt `thread_support`; chèn CSS/JS chặn kéo trang/zoom cảm ứng & menu chuột phải trên canvas. |
| **Android (Google Play)** | `Android` | `build/android/CSCatDog.aab` | Gradle `.aab`, `min_sdk=24`, `target_sdk=36`, `armeabi-v7a` + `arm64-v8a`, `com.donutbitestudio.cscatdog`, toàn màn hình immersive, kèm plugin AdMob Android. |
| **iOS (App Store)** | `iOS` | `build/ios/CSCatDog.ipa` | `arm64`, `min_ios_version=15.0`, `com.donutbitestudio.cscatdog`, khai báo `PrivacyInfo.xcprivacy`, chuỗi ATT song ngữ, icon `1024×1024` RGB8 không alpha, Launch Storyboard. |
| **Desktop** | Editor / Native | Nhị phân cục bộ | Hỗ trợ đủ Pointer Lock + macOS `Ctrl+Click`; AdMob chạy chế độ không tác động / giả lập debug an toàn. |

---

## 7. Các mối quan tâm Xuyên suốt (Cross-Cutting Concerns)

- **Quản lý Âm thanh**: Pool 16 kênh SFX tách biệt khỏi kênh `VoiceAnnouncerPlayer` giúp giọng đọc chuỗi hạ gục không làm cắt tiếng súng và ngược lại. `set_ad_mute(true)` tắt toàn bộ âm thanh sạch sẽ khi mở quảng cáo toàn màn hình.
- **Độ rõ hình ảnh & Bóng đổ**: Cân bằng phơi sáng `ProceduralSkyMaterial` (`<= 0.95`) và nắng `DirectionalLight3D` (`<= 1.25`); viewmodel góc nhìn thứ nhất tắt đổ bóng (`SHADOW_CASTING_SETTING_OFF` để tránh bóng súng lơ lửng), trong khi `_player_shadow_rig` dựng thân Chó/Mèo chuẩn phe với `SHADOW_CASTING_SETTING_SHADOWS_ONLY`.
- **Kiểm thử tự động**: `tests/run_tests.gd` chạy **344 assertions** ở chế độ headless bao phủ toán học, logic bot, UI, cảm ứng, Safe Area, 6 bản đồ, Đặt Bom, chuỗi hạ gục, Joycon Editor và tài nguyên Store.
