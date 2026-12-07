# Architecture Requirements & Design Document (ARD) — Water Cat Dog

- **Dự án**: Water Cat Dog // Tactical Bot FPS (`v1.0.0`)
- **Engine**: Godot 4.7.2 (`GL Compatibility` renderer)
- **Nền tảng mục tiêu**: Desktop (macOS / Windows / Linux), Web (HTML5 / WebGL — hỗ trợ cả Desktop Web & Mobile Web), Android, iOS
- **Định hướng màn hình**: Landscape (`1280×720`, stretch `canvas_items` / `expand`, `sensor_landscape`)
- **Ngôn ngữ giao diện**: Song ngữ Tiếng Việt (`vi`) & Tiếng Anh (`en`)

---

## 1. Mục tiêu Kiến trúc & Yêu cầu Phi chức năng (NFR)

1. **Zero-Asset Dependency cho 3D & Audio**: Toàn bộ mô hình 3D (10 vũ khí viewmodel, mô hình vũ khí rơi trên đất, bot, bản đồ Dust Sector), texture (sandstone, concrete, wood, metal) và 16 hiệu ứng âm thanh WAV đều được sinh thủ tục (procedural) lúc khởi động — giúp gói build Web/Mobile cực nhẹ và không phụ thuộc asset bản quyền ngoài.
2. **Đa nền tảng Input an toàn (Desktop + Mobile Native + Mobile Web)**:
   - Desktop: Mouse Pointer Lock + bàn phím (`WASD`, `Ctrl`/`C`, `Space`, `1-5`, `G`/`F`, `E`, `R`, `B`, `Esc`), kèm xử lý tương thích macOS (`Ctrl + Click` remapped thành `MOUSE_BUTTON_RIGHT`).
   - Mobile / Touch: Hệ thống Joycon & nút cảm ứng biểu tượng vector (không chữ), tách vùng đa điểm nghiêm ngặt (trái di chuyển, phải ngắm & thao tác), ẩn toàn bộ phím tắt desktop (`[B]`, `[Esc]`, `[1]`–`[5]`, `[E]`, `RMB`), chặn hoàn toàn sự kiện chuột giả lập từ trình duyệt di động.
3. **Hiệu suất ổn định khi chơi dài phiên (Zero-Thrash Runtime)**:
   - Không cấp phát rác UI (`StyleBoxFlat`, node Killfeed) hay mảng tạm trong vòng lặp vật lý 60Hz.
   - Cache toàn bộ mesh primitive, material tĩnh và dữ liệu bản đồ tĩnh cho Radar.
4. **Monetization cân bằng, bảo vệ Retention**:
   - Không dùng Banner (màn hình ngang diện tích hẹp, dễ bấm nhầm, tốn RAM WebView).
   - Tập trung **Rewarded** (tự nguyện) + **Interstitial** có kiểm soát tại điểm dừng Game Over.
5. **Kiểm thử tự động Headless**: Toàn bộ logic đạn đạo, logic bot, kinh tế, đa điểm cảm ứng, lựu đạn, rơi/nhặt súng và cấu hình phát hành được kiểm chứng tự động qua `tests/run_tests.gd`.

---

## 2. Kiến trúc Phân lớp & Cấu trúc Mã nguồn

```mermaid
flowchart TD
    subgraph Autoloads["Autoload Singletons"]
        Audio["TacticalAudioManager\n(scripts/audio/TacticalAudio.gd)"]
        Ads["AdManagerNode\n(scripts/autoload/ad_manager.gd)"]
    end

    subgraph Core["Pure Domain & Rules (RefCounted)"]
        Types["GameTypes\nWeapons / Enums"]
        Rules["GameRules\nBallistics / Spread / AABB / Bot Logic"]
        Map["MapData\nColliders / Spawns / Cover"]
        Loc["Localization\nVI/EN + settings.cfg"]
    end

    subgraph World["Procedural 3D Generation"]
        Tex["ProceduralTextures"]
        Arena["ArenaBuilder\nDust Sector + Sky/Sun"]
        Models["ProceduralModels\nCached Meshes, VMs, Bots, Pickups"]
    end

    subgraph Controller["Simulation Controller"]
        FPS["FpsGameController\n(scenes/Main.tscn)"]
    end

    subgraph UI["Presentation & Input Layer (CanvasLayer)"]
        GameUI["GameUI\nTitle / HUD / Buy / Pause / GameOver"]
        Crosshair["CrosshairControl\nCrosshair / Scope / Charge Bar"]
        Radar["RadarControl\nCached Static Map + Blips"]
        Touch["TouchControls\nMulti-Touch Joycon + Vector Icons"]
        Icons["WeaponIcons\nProcedural Buy Thumbnails"]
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
    GameUI --> Touch
    GameUI --> Icons
    GameUI --> Ads
    Touch -- "virtual move / look / fire / charge / pickup" --> FPS
    Loc --> GameUI
    Loc --> FPS
```

### Danh mục module chính

| Lớp          | File                                                                  | Trách nhiệm chính                                                                                                                                                               |
| ------------ | --------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Core**     | `scripts/core/GameTypes.gd`                                           | Định nghĩa enum (`GamePhase`, `WeaponCategory`, `BotDifficulty`, `BotArchetype`, `BotAIState`, `HitRegion`) và thông số 10 vũ khí.                                              |
| **Core**     | `scripts/core/GameRules.gd`                                           | Tính sát thương đạn đạo/xuyên tường/giáp, pattern độ giật, độ tản đạn động, va chạm AABB zero-allocation, kiểm tra kinh tế mua đồ và máy trạng thái bot.                     |
| **Core**     | `scripts/core/MapData.gd`                                             | Dữ liệu hình học Dust Sector, danh sách collider AABB, điểm spawn, lộ trình tuần tra và các vị trí nấp (`COVER_SPOTS`).                                                         |
| **Core**     | `scripts/core/Localization.gd`                                        | Quản lý chuỗi song ngữ VI/EN và lưu cài đặt người dùng (`user://settings.cfg`).                                                                                                 |
| **World**    | `scripts/world/ProceduralTextures.gd`, `ArenaBuilder.gd`              | Sinh texture thủ tục và dựng đấu trường 3D, ánh sáng mặt trời/bầu trời (`ProceduralSkyMaterial`), bóng đổ, tảng đá sa mạc (`MultiMesh`).                                        |
| **Models**   | `scripts/models/ProceduralModels.gd`                                  | Dựng mô hình bo tròn 3D (không dùng raw `BoxMesh`) cho 10 viewmodel, Bot rig, lựu đạn và vũ khí rơi trên đất (`build_world_weapon_pickup`), kèm cache mesh/material dùng chung. |
| **Game**     | `scripts/game/FpsGameController.gd`                                   | Vòng lặp mô phỏng FPS 60Hz: di chuyển người chơi, bắn súng, nạp đạn, gồng ném lựu đạn, bot, rơi & nhặt đổi súng, pool tracer/particle và phát snapshot HUD.                  |
| **UI**       | `scripts/ui/GameUI.gd`                                                | Giao diện Title, HUD chiến đấu, Kho Vũ Khí, Pause, Game Over, thông báo đổi súng, Toast và thích ứng bố cục Desktop ↔ Mobile.                                                   |
| **UI**       | `scripts/ui/TouchControls.gd`                                         | Bộ điều khiển cảm ứng đa điểm độc lập theo từng `finger_id`, biểu tượng vector thuần (Fire, Jump, Crouch, Reload, Scope, Pickup/Swap, HE, Flash).                               |
| **UI**       | `scripts/ui/CrosshairControl.gd`, `RadarControl.gd`, `WeaponIcons.gd` | Vẽ tâm ngắm động, ống ngắm AWP, thanh lực gồng lựu đạn, hiệu ứng chói/sát thương, ra-đa chiến thuật và thumbnail vũ khí.                                                        |
| **Autoload** | `scripts/audio/TacticalAudio.gd`                                      | Tổng hợp sẵn 16 mẫu `AudioStreamWAV` trong bộ nhớ, phát qua pool 16 `AudioStreamPlayer`, hỗ trợ mute khi xem quảng cáo.                                                         |
| **Autoload** | `scripts/autoload/ad_manager.gd`                                      | Lớp bọc AdMob nạp động (Poing Studios v5.1.0), quản lý Consent UMP/GDPR, Rewarded và Interstitial (chạy sạch trên Web không cần plugin).                                        |

---

## 3. Kiến trúc các Hệ thống Gameplay Cốt lõi

### 3.1. Hệ thống Đạn đạo & Độ chính xác AWP

- **Đồng bộ Camera trước khi bắn**: Trong `_update_player()`, vị trí và góc xoay của `Camera3D` được cập nhật từ `player_pos`, `player_yaw`, `player_pitch` **trước** khi gọi `_try_fire_weapon()`, loại bỏ độ trễ 1 frame khi vẩy tâm (flick shot).
- **Gốc & trục tia bắn**: Tia đạn luôn xuất phát từ `camera.global_position` dọc theo `-camera.global_transform.basis.z`.
- **Không lệch tâm trước phát bắn đầu**: Độ giật `kick` chỉ được cộng vào camera _sau_ khi nổ súng; không cộng lệch vào `ray_dir` ở viên đầu tiên (`shot_idx == 0`) hay khi bắn súng bắn tỉa đang bật ống ngắm.
- **Ổn định ống ngắm AWP**: Khi `is_scoped == true`, rung nhún theo bước chạy (`bob_y`) bị tắt (`0.0`); khi đứng yên/ngồi trên mặt đất (`horiz_speed < 0.35 m/s`), `spread = 0.0` cho độ chính xác tuyệt đối vào chấm đỏ giữa ống ngắm.

### 3.2. Lựu đạn Giữ gồng lực & Ném xa (HE & Flashbang)

- **Máy trạng thái gồng lực**: `_grenade_charging`, `_grenade_charge_kind`, `_grenade_charge_ratio` (`0.0 → 1.0` trong `GRENADE_CHARGE_TIME = 0.90s`), `_grenade_charge_source`.
- **Vật lý ném**:
  - Vận tốc ban đầu nội suy tuyến tính từ `14.5 m/s` (chạm nhanh) đến `31.5 m/s` (gồng đầy), góc nâng `3.2 → 6.2 m/s`, cộng thêm `35%` vận tốc ngang của người chơi.
  - Thời gian nổ (`fuse`) tự giãn theo lực ném (HE: `1.45s → 2.05s`; Flashbang: `1.20s → 1.75s`) để lựu đạn kịp bay tới mục tiêu xa.
- **Điều khiển đồng nhất**:
  - **PC**: Giữ `G` / `F` hoặc giữ Chuột trái khi đang cầm slot `4`/`5` → thả để ném; bấm Chuột phải hoặc đổi slot để hủy an toàn.
  - **Mobile**: Giữ nút biểu tượng `HE` / `Flash` (hoặc nút `Fire` khi cầm lựu đạn) → thả để ném; hiển thị đồng thời vòng cung lực quanh nút và thanh lực dưới tâm ngắm.

### 3.3. bot, Loại bỏ Xác & Rơi/Nhặt đổi Vũ khí

- **Hành vi khi Bot bị hạ gục**:
  - Tắt toàn bộ hitbox `Area3D` và tia laser ngay lập tức.
  - Sinh khẩu súng 3D tương ứng (`bot["weapon_id"]`) tại vị trí rơi trên mặt đất qua `_spawn_dropped_weapon()` với lượng đạn hợp lý (tối thiểu 50% băng đạn + 50% dự trữ) cùng vòng nhận diện dưới sàn.
  - Sau `0.25s` hoạt ảnh ngã ngắn, giải phóng hoàn toàn node xác bot (`queue_free()`) kèm hiệu ứng bụi — chỉ để lại khẩu súng trên sân.
- **Nhặt & Đổi súng (`try_pickup_nearby_weapon`)**:
  - Quét súng rơi trong bán kính `2.6m` (ưu tiên khẩu gần hướng nhìn).
  - Hiển thị gợi ý trên HUD (`[E] ĐỔI SANG <Súng>` trên Desktop; `ĐỔI SANG <Súng>` + nút biểu tượng Swap trên Mobile).
  - Đổi súng vào đúng slot (slot 1 súng chính / slot 2 súng phụ) và thả khẩu súng cũ xuống đất kèm số đạn hiện tại; tự dọn sạch mọi súng rơi khi sang hiệp mới.

### 3.4. Hệ thống Điều khiển Đa điểm (Mobile & Mobile Web)

- Tách vùng không chồng lấn: nửa trái (`x < 48%`, `y >= 24%`) chỉ dành riêng cho `_move_finger`; nửa phải (`x >= 48%`) chỉ dành cho `_look_finger` và cụm nút tác chiến.
- Tính delta xoay camera thủ công theo vị trí từng `finger_id` (`_finger_last_pos`), lọc bỏ bước nhảy bất thường của trình duyệt (`MAX_LOOK_STEP_PX`), chuẩn hóa theo chiều cao viewport (`720 / vp_h`).
- Khi `_touch_controls_enabled == true`, `FpsGameController` chặn toàn bộ `InputEventMouseButton` và `InputEventMouseMotion` giả lập từ mobile browser.

---

## 4. Kiến trúc Hiệu suất & Quản lý Bộ nhớ

| Điểm nghẽn đã giải quyết                                          | Giải pháp kiến trúc                                                                                                                                                                   |
| ----------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Cấp phát ~400+ `StyleBoxFlat`/giây trong HUD                      | Cache `StyleBoxFlat` trong `_btn_style_cache` theo khóa màu + dirty-check cho từng nút slot, Buy Menu và nút trạng thái.                                                              |
| Tạo/hủy node Killfeed 20 lần/giây                                 | Theo dõi `_killfeed_version` và ngôn ngữ; chỉ dựng lại danh sách Killfeed khi có mạng hạ gục mới hoặc đổi ngôn ngữ.                                                                   |
| Cập nhật Pause/GameOver khi đang ẩn & vẽ lại Crosshair/Radar thừa | Chỉ cập nhật thống kê modal khi phase tương ứng đang hiển thị; dirty-check `CrosshairControl`; pre-cache rect bản đồ tĩnh trong `RadarControl`.                                       |
| Cấp phát ~50k–150k `Array`/giây trong `intersect_segment_aabb()`  | Unroll trực tiếp 3 trục X/Y/Z bằng biến `float` cục bộ (**0 heap allocation**).                                                                                                       |
| Quét LOS & Cover của 5 Bot mỗi physics frame 60Hz                 | Throttle LOS mỗi `0.08s` (~12.5Hz) và quét `COVER_SPOTS` mỗi `0.30s` theo từng bot.                                                                                                   |
| Tạo mới Mesh/Material GPU mỗi hiệp đấu & mỗi lần ném lựu đạn      | Cache `CylinderMesh`, `CapsuleMesh`, `SphereMesh`, `TorusMesh`, `ArrayMesh` (rounded box) và chia sẻ material tĩnh trong `ProceduralModels` + dùng chung laser mesh/material cho Bot. |
| Duyệt 96 hạt particle khi rỗng                                    | Theo dõi `_active_particle_count` và bỏ qua toàn bộ vòng lặp cập nhật `MultiMesh` khi bằng `0`.                                                                                       |
| Rò rỉ mảng `_keep_alive` trong `AdManagerNode`                    | Thay bằng biến tham chiếu theo vòng đời từng loại quảng cáo, gán `null` ngay khi tải xong hoặc đóng quảng cáo.                                                                        |

---

## 5. Kiến trúc Quảng cáo (Monetization) & Lưu trữ

### 5.1. Chính sách Quảng cáo (`scripts/autoload/ad_manager.gd`)

- **Chỉ giữ 2 định dạng tối ưu cho FPS màn hình ngang** (đã loại bỏ hoàn toàn Banner):
  1. **Rewarded Video (chủ lực)**:
     - Kho Vũ Khí (Buy Menu): nút `XEM QC · +$1500` → cộng ngay `$1500` trong trận.
     - Màn hình Game Over: nút `XEM QC · +$1500 TRẬN SAU` → tích lũy thưởng khởi đầu trận kế tiếp (tối đa 1 lần/màn Game Over).
  2. **Interstitial (phụ trợ có kiểm soát)**:
     - Chỉ kích hoạt tại điểm dừng tự nhiên khi bấm **Chơi lại** hoặc **Menu chính** từ màn hình Game Over.
     - Giới hạn tần suất: `INTERSTITIAL_SESSION_GRACE = 120s`, `INTERSTITIAL_MIN_INTERVAL = 180s`, `INTERSTITIAL_MAX_PER_SESSION = 6`.
- **An toàn chính sách & Build**:
  - Xin Consent **UMP/GDPR** trước khi khởi tạo SDK; bật nút _Tùy chọn quảng cáo_ khi `privacy_options_required() == true`.
  - Bản Debug tự động dùng `TEST_IDS`; bản Release dùng `PROD_IDS`. Bản Web loại bỏ `addons/` khi export và chạy sạch nhờ nạp class động.

### 5.2. Lưu trữ Cục bộ (`user://settings.cfg`)

- `[ui] language`: `"vi"` hoặc `"en"`
- `[input] touch_mode`: `"auto"`, `"on"`, hoặc `"off"`

---

## 6. Kiểm thử & Quy trình Phát hành

### 6.1. Bộ Kiểm thử Tự động (`tests/run_tests.gd`)

Chạy headless không cần mở GUI (hiện gồm **170 assertions**):

```bash
HOME=/tmp/godot_home /Applications/Godot.app/Contents/MacOS/Godot --headless --path /Users/minhthong/code/water-cat-dog --script res://tests/run_tests.gd
```

Bao phủ: đạn đạo & xuyên tường, pattern giật, spread động & độ chính xác AWP, kinh tế mua đồ, va chạm AABB, bot, đa ngôn ngữ VI/EN, icon vũ khí, cấu hình AdMob & release assets, đa điểm TouchControls, crouch-fire macOS, gồng ném lựu đạn xa, bot chết rơi súng & nhặt đổi, và cache UI StyleBox.

### 6.2. Xuất bản Web / Mobile

- **Web Release**:
  ```bash
  /Applications/Godot.app/Contents/MacOS/Godot --headless --path /Users/minhthong/code/water-cat-dog --export-release Web /Users/minhthong/code/water-cat-dog/build/web/index.html
  ```
- **Android / iOS & Store Checklist**: Xem chi tiết tại `docs/PHAT-HANH.md` và `docs/QUANG-CAO-A-Z.md`.
