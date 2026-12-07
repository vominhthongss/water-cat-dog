# Software Design Document (SDD) — CS Cat Dog

> **Standards**: arc42 & IEEE 1016  
> **Document Version**: 1.0.0  
> **Engine**: Godot 4.7.2 (`GL Compatibility`)  
> **Language**: English | [Tiếng Việt](../../vi/02-architecture-design/sdd.md)

---

## 1. Introduction & Architecture Goals

CS Cat Dog is architected as a **single-scene, data-driven, procedurally constructed 3D FPS** running on Godot 4.7.2. The architecture prioritizes five quality attributes:

1. **Zero-Asset Runtime Synthesis**: 3D arenas, smooth character/weapon meshes, surface textures, UI weapon SVGs, and 22 core sound effects are synthesized in code so builds remain lightweight and portable across Desktop, WebGL, Android, and iOS.
2. **Deterministic, Decoupled Domain Logic**: Pure mathematical rules (`GameTypes`, `GameRules`, `MapData`, `Localization`) live in `RefCounted` classes with zero scene-tree coupling, enabling instant headless unit testing.
3. **Zero-Thrash 60 Hz Simulation**: Object pooling, mesh/material caching, `StyleBoxFlat` caching, dirty-checked canvas controls, and zero-allocation slab AABB intersection eliminate runtime GC/stutter during long sessions.
4. **Cross-Platform Input Isolation**: Desktop Pointer Lock, macOS `Ctrl+Click` remapping, Native Mobile multi-touch, and Mobile Web touch browsers coexist cleanly via explicit input-mode separation.
5. **Safe Dynamic Monetization**: Mobile AdMob SDK classes are dynamically discovered at runtime so Web and Desktop builds compile and execute cleanly even when `addons/` is stripped.

---

## 2. System Context

```mermaid
flowchart LR
    Player["Player\n(Desktop / Web / Android / iOS)"]
    App["CS Cat Dog Client\n(Godot 4.7.2 · Main.tscn)"]
    LocalFS["Local Storage\n(user://settings.cfg)"]
    AdMob["Google AdMob & UMP SDK\n(Android / iOS Only)"]
    WebPolicy["Static Website\n(Privacy Policy & app-ads.txt)"]

    Player -- "Keyboard/Mouse or Multi-Touch" --> App
    App -- "3D WebGL/GL Video + Procedural/Voice Audio" --> Player
    App <--> LocalFS
    App <-- "Consent (UMP/GDPR/ATT) & Rewarded/Interstitial" --> AdMob
    App -- "OS.shell_open(privacy_url)" --> WebPolicy
```

---

## 3. Building Block View (Layered Architecture)

```mermaid
flowchart TD
    subgraph Autoloads["Autoload Singletons"]
        Audio["TacticalAudioManager\nscripts/audio/TacticalAudio.gd"]
        Ads["AdManagerNode\nscripts/autoload/ad_manager.gd"]
    end

    subgraph Core["Pure Domain & Rules (RefCounted)"]
        Types["GameTypes\nEnums & 10 Weapon Specs"]
        Rules["GameRules\nBallistics / Spread / AABB / Bot Logic"]
        Map["MapData\n6 Maps / Spawns / Cover / Bomb Sites"]
        Loc["Localization\nVI/EN Strings & user://settings.cfg"]
        Info["AppInfo\nSingle-source project.godot Metadata"]
    end

    subgraph World["Procedural 3D Generation"]
        Tex["ProceduralTextures\nSandstone / Concrete / Wood / Metal / Decals"]
        Arena["ArenaBuilder\n6 Themed Arenas + Sky/Sun + Landmarks"]
        Models["ProceduralModels\nCached Meshes, 2-Hand VMs, Dog/Cat Rigs, C4, Pickups"]
    end

    subgraph Controller["Simulation Controller (scenes/Main.tscn)"]
        FPS["FpsGameController\n60Hz Physics / Ballistics / Bomb / Bots / Pools"]
    end

    subgraph UI["Presentation & Input Layer (CanvasLayer)"]
        GameUI["GameUI\nTitle / HUD / Buy / Settings / Pause / GameOver / Joycon Editor"]
        Crosshair["CrosshairControl\nDynamic Crosshair / AWP Scope / Charge Bar / Vignette"]
        Radar["RadarControl\nCached Map Props + Sites + C4 + Ally/Enemy Blips"]
        KillBadge["KillBadgeControl\n5-Point Star Kill Mark & Multi-Kill Banner"]
        Touch["TouchControls\nMulti-Touch Joycon + Vector Icons + Safe Area + Layout Editor"]
        Icons["WeaponIcons\nCached SVG-to-ImageTexture Thumbnails"]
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

### Module Responsibility Catalog

| Layer | File | Responsibilities |
| --- | --- | --- |
| **Scene Entry** | `scenes/Main.tscn` | Minimal root scene binding `Main` (`FpsGameController`) and child `GameUI` (`CanvasLayer`). |
| **Core** | `scripts/core/GameTypes.gd` | Enums (`GamePhase`, `Team`, `MapMode`, `BombState`, `WeaponCategory`, `BotDifficulty`, `BotArchetype`, `BotAIState`, `HitRegion`) and specifications for all 10 weapons. |
| **Core** | `scripts/core/GameRules.gd` | Ballistic damage/penetration/armor formulas, burst recoil lookup, dynamic spread, purchase validation, horizontal/floor AABB collision, zero-allocation segment-AABB ray test, bot state transitions, difficulty tuning. |
| **Core** | `scripts/core/MapData.gd` | Registry for 6 maps (`dust_sector`, `cargo_dock`, `old_citadel`, `snow_outpost`, `killhouse`, `night_refinery`), props, cover spots, 10 CT & 10 T spawns per map, bomb site coordinates, patrol route builder, and lighting/color themes. |
| **Core** | `scripts/core/Localization.gd` | Bilingual `vi`/`en` string dictionary and `ConfigFile` persistence (`user://settings.cfg`) for language, touch mode, camera sensitivity, invert X/Y, and custom Joycon layout. |
| **Util** | `scripts/util/app_info.gd` | Reads app metadata (`name`, `short_name`, `version`, `developer`, `website`, `support_email`, `privacy_url`) from `project.godot`. |
| **World** | `scripts/world/ProceduralTextures.gd` | Deterministically generates `128×128` matte sandstone, concrete, wood crate, corrugated metal, and `64×64` Site A/B decal `ImageTexture`s (seed `42017`). |
| **World** | `scripts/world/ArenaBuilder.gd` | Builds themed 3D arenas, `ProceduralSkyMaterial` + `DirectionalLight3D` shadows, perimeter walls, rocks (`MultiMesh`), bomb site decals, and signature landmarks per map. |
| **Models** | `scripts/models/ProceduralModels.gd` | Builds cached smooth meshes (rounded boxes, spline tubes, organic lofts, capsules/cylinders/spheres/tori — `0` raw `BoxMesh`) for 10 2-hand 5-finger viewmodels, CT Police Dog / T Robber Cat articulated rigs, player `SHADOWS_ONLY` shadow rig, C4 bomb, grenades, and ground weapon pickups. |
| **Controller** | `scripts/game/FpsGameController.gd` | 60 Hz simulation loop: freeze countdown, player kinematics, camera-first shooting, AWP bolt-rescope, hold-to-charge grenades, C4 plant/defuse, Bot Behavior, corpse cleanup + weapon drop/pickup, spectator mode, tracer/particle pools, and HUD snapshot publishing. |
| **UI** | `scripts/ui/GameUI.gd` | Sharp-corner (`0px` radius) UI orchestration across Title, Settings, Tactical HUD, Buy Menu, Pause, Game Over, Pre-Match Joycon Editor, Toast notifications, and Safe Area margin synchronization. |
| **UI** | `scripts/ui/TouchControls.gd` | Multi-touch overlay with strict left/right zone isolation, per-finger delta tracking, vector-drawn buttons, display Safe Area polling (handling 180° landscape flips), and interactive drag/scale/opacity edit mode. |
| **UI** | `scripts/ui/CrosshairControl.gd` | Dirty-checked overlay for emerald dynamic crosshair, AWP optic scope mask/reticle, hitmarker X, grenade power charge bar, damage vignette, and flashbang whiteout. |
| **UI** | `scripts/ui/RadarControl.gd` | `132×132` minimap with pre-cached static map rectangles, Bomb Site zones, pulsing C4 marker, color-coded Ally/Enemy/Blinded blips, and rotated player heading arrow. |
| **UI** | `scripts/ui/KillBadgeControl.gd` | Animated 5-point metallic bevel star kill mark and escalating multi-kill banner (`DOUBLE KILL` through `UNSTOPPABLE`). |
| **UI** | `scripts/ui/WeaponIcons.gd` | Cached procedural SVG-to-`ImageTexture` thumbnails for all 10 weapons + Kevlar+Helmet. |
| **Autoload** | `scripts/audio/TacticalAudio.gd` | Synthesizes 22 `AudioStreamWAV` effects (`22,050 Hz`, 16-bit mono) played via a 16-player round-robin pool plus a dedicated `VoiceAnnouncerPlayer` loading 12 faction voice WAVs (`assets/audio/voices/`). |
| **Autoload** | `scripts/autoload/ad_manager.gd` | Dynamically loads Poing Studios AdMob `v5.1.0` classes, runs UMP/GDPR consent, enforces Game Over Interstitial pacing, runs debug reward simulation off-mobile, and mutes `TacticalAudio` during full-screen ads. |

---

## 4. Runtime View (Key Technical Flows)

### 4.1 60 Hz Physics Tick & Snapshot Pipeline

```mermaid
sequenceDiagram
    participant Engine as Godot _physics_process(dt)
    participant FPS as FpsGameController
    participant Rules as GameRules
    participant Audio as TacticalAudioManager
    participant UI as GameUI

    Engine->>FPS: step_simulation(min(dt, 0.05))
    alt Round Freeze Active (> 0s)
        FPS->>FPS: Tick countdown (3->2->1), allow look only
        FPS->>Audio: play_countdown_tick() / play_lets_go(team)
    else Active Combat
        FPS->>FPS: _update_player(dt) -> kinematics + AABB collision
        FPS->>FPS: Sync Camera3D transform BEFORE fire check
        FPS->>Rules: compute_dynamic_spread() & calculate_ballistic_damage()
        FPS->>Audio: play_gunshot() / play_hitmarker() / play_multikill()
        FPS->>FPS: _update_bots(dt) (throttled LOS/Cover)
        FPS->>FPS: _update_grenades(dt), _update_bomb(dt), _update_dropped_weapons(dt)
    end
    FPS->>FPS: _update_effects(dt) (tracers, MultiMesh particles, timers)
    FPS->>UI: hud_updated(snapshot) (throttled ~20Hz + immediate on key events)
    UI->>UI: Dirty-checked HUD, Crosshair, Radar, KillBadge, TouchControls updates
```

### 4.2 Ballistics & AWP Pinpoint Shot Synchronization
1. `_update_player()` resolves movement, crouch eye height (`1.62m` standing / `1.12m` crouched), and updates `camera.position` and `camera.rotation` **before** calling `_try_fire_weapon()`. This removes 1-frame flick-shot lag.
2. Ray origin is `camera.global_position`; direction is `-camera.global_transform.basis.z`.
3. Recoil kick is applied to the camera **after** the shot resolves; the first shot (`shot_idx == 0`) and scoped AWP shots suffer zero pre-shot recoil deflection.
4. While `is_scoped == true`, walk-bob is disabled (`0.0`). On AWP fire, `is_scoped` immediately toggles `false`, `_awp_rescope_pending = true`, bolt-cycle animation and sound run, and the scope automatically re-engages when `_awp_bolt_timer` finishes.

### 4.3 Hold-to-Charge Grenade State Machine
- **States**: Idle → Charging (`_grenade_charging = true`, `_grenade_charge_ratio` ramps `0.0 → 1.0` over `0.90s`) → Released (spawns bouncing physics projectile) or Cancelled (slot switch, right-click, pause, or app backgrounding).
- **Kinematics**:
  - Launch speed: `lerp(14.5, 31.5, charge_ratio)` + `35%` player horizontal velocity inheritance.
  - Upward boost: `lerp(3.2, 6.2, charge_ratio)`.
  - Dynamic fuse: HE `1.45s → 2.05s`; Flashbang `1.20s → 1.75s`.
- **Feedback**: `CrosshairControl` renders a charge bar below the crosshair; `TouchControls` renders an arc around the held grenade button.

### 4.4 Bot Elimination, Corpse Cleanup & Weapon Pickup
1. On lethal damage, `_handle_bot_eliminated()` immediately disables all `Area3D` hitboxes (`_disable_bot_hitboxes`) and hides the bot's laser sight.
2. `_spawn_dropped_weapon()` spawns a rounded 3D pickup (`ProceduralModels.build_world_weapon_pickup`) carrying at least 50% magazine + 50% reserve ammo and a ground highlight ring.
3. After a `0.25s` fall timer (`ko_timer`), the bot rig is freed (`queue_free()`) with a dust burst, leaving only the pickup on the arena floor.
4. `_update_dropped_weapons()` scans pickups within `2.6m`, prioritizing the weapon closest to the camera forward vector. Pressing `E` (or tapping the touch Pickup button) swaps into the matching slot (`1` or `2`), drops the player's previous weapon with its current ammo, and initiates the weapon equip animation.

### 4.5 Multi-Touch Isolation & Joycon Customization
- **Strict Finger Ownership**: Left zone (`x < 48%`, `y >= 24%`) binds `_move_finger`; right zone (`x >= 48%`) binds `_look_finger` and combat buttons. Extra touches never hijack an active move or look finger.
- **Per-Finger Manual Delta**: Camera look computes `event.position - _finger_last_pos[index]` instead of trusting `event.relative` (which spikes on some mobile browsers), clamped by `MAX_LOOK_STEP_PX = 180.0` and normalized by viewport height (`720.0 / vp_h`).
- **Synthetic Mouse Blocking**: When `_touch_controls_enabled == true`, `FpsGameController._unhandled_input()` ignores emulated mouse clicks and motions generated by mobile browsers.
- **Pre-Match Layout Editor**: In `TITLE` phase on touch-enabled devices, players can reposition, scale (`0.60–1.60`), and fade (`0.25–1.00`) all 10 controls. Coordinates are stored normalized `[0.0, 1.0]` inside the Safe Area bounds in `user://settings.cfg` (`[touch_layout]`).

---

## 5. Performance & Memory Architecture

| Runtime Bottleneck | Architectural Mitigation |
| --- | --- |
| ~400+ `StyleBoxFlat` allocations/sec in HUD | `_btn_style_cache` keyed by color/border tuple + per-control dirty checks in `GameUI`. |
| Rebuilding Killfeed nodes 20×/sec | Track `_killfeed_version` + language; rebuild only on new elimination or language switch. |
| Redrawing hidden modals, Crosshair, Radar | Refresh Pause/GameOver stats only while visible; epsilon dirty-check in `CrosshairControl`; pre-cached `Rect2` map geometry in `RadarControl`. |
| ~50k–150k temporary `Array` allocations/sec in ray-AABB checks | Unrolled X/Y/Z float slab test in `GameRules.intersect_segment_aabb()` (**0 heap allocations**). |
| 60 Hz LOS & Cover scans across up to 19 bots | Per-bot throttled LOS (`0.08s`, ~12.5 Hz) and `COVER_SPOTS` scan (`0.30s`). |
| GPU mesh/material churn per round/grenade | Static primitive/material caches in `ProceduralModels` + shared bot laser mesh/material. |
| Updating 96 particle instances when idle | `_active_particle_count` counter skips the entire `MultiMesh` loop when `0`. |
| Unbounded listener array leak in `AdManagerNode` | Replaced `_keep_alive` array with dedicated lifecycle-scoped references nulled immediately on load/dismiss. |

---

## 6. Deployment View

| Target | Preset (`export_presets.cfg`) | Artifact Path | Key Packaging Characteristics |
| --- | --- | --- | --- |
| **Web (HTML5/WebGL)** | `Web` | `build/web/index.html` | Excludes `addons/`, `tests/`, `tools/`, `store/`, `docs/`; `thread_support=false`; custom CSS/JS disables touch scroll/zoom & canvas right-click menu. |
| **Android (Google Play)** | `Android` | `build/android/CSCatDog.aab` | Gradle `.aab`, `min_sdk=24`, `target_sdk=36`, `armeabi-v7a` + `arm64-v8a`, `com.donutbitestudio.cscatdog`, immersive mode, AdMob Android plugin included. |
| **iOS (App Store)** | `iOS` | `build/ios/CSCatDog.ipa` | `arm64`, `min_ios_version=15.0`, `com.donutbitestudio.cscatdog`, `PrivacyInfo.xcprivacy` declarations, ATT bilingual plist string, RGB8 `1024×1024` icon, Launch Storyboard splash. |
| **Desktop** | Editor / Native export | Local binary | Full keyboard/mouse Pointer Lock + macOS `Ctrl+Click` compatibility; AdMob runs in safe no-op / debug simulator mode. |

---

## 7. Cross-Cutting Concerns

- **Audio Management**: 16-channel SFX pool + 1 dedicated voice announcer channel prevents voice callouts from clipping gunfire and vice versa. `set_ad_mute(true)` suspends all audio cleanly during full-screen ads.
- **Visual Clarity & Shadows**: Balanced `ProceduralSkyMaterial` exposure (`<= 0.95`), `DirectionalLight3D` energy (`<= 1.25`), first-person viewmodels have `SHADOW_CASTING_SETTING_OFF` (no floating gun shadow), while `_player_shadow_rig` renders a faction-accurate Dog/Cat body with `SHADOW_CASTING_SETTING_SHADOWS_ONLY`.
- **Automated Verification**: `tests/run_tests.gd` executes **344 assertions** headlessly across math, bot logic, UI, touch, Safe Area, 6 maps, bomb mode, kill streaks, Joycon editor, and store assets.
