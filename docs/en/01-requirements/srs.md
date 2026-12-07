# Software Requirements Specification (SRS) — CS Cat Dog

> **Standard**: IEEE 29148:2018  
> **Document Version**: 1.0.0  
> **Product**: CS Cat Dog // Tactical Bot FPS (`v1.0.0`)  
> **Engine**: Godot 4.7.2 (`GL Compatibility`)  
> **Language**: English | [Tiếng Việt](../../vi/01-requirements/srs.md)

---

## 1. Introduction

### 1.1 Purpose
This Software Requirements Specification (SRS) defines the functional requirements, non-functional requirements, external interfaces, and operational constraints for **CS Cat Dog**, a cross-platform 3D tactical first-person shooter (FPS) built on Godot 4.7.2. It serves as the single authoritative baseline for engineering, QA automation (`tests/run_tests.gd`), release engineering, and future feature development.

### 1.2 Scope
CS Cat Dog delivers offline, single-player tactical team combat with rule-based allied and hostile bots across **6 procedurally themed 3D arenas** and **2 game modes** (Bomb Defusal and Team Battle), supporting up to **10v10** matches. All 3D geometry, weapon viewmodels, character rigs (CT Police Dogs & T Robber Cats), surface textures, weapon buy-menu thumbnails, and 22 core sound effects are procedurally generated at runtime, paired with 12 lightweight faction voice announcer clips.

Supported target platforms:
- **Desktop**: macOS, Windows, Linux
- **Web**: HTML5 / WebGL (Desktop Web and Mobile Web, static-host compatible without COOP/COEP headers)
- **Mobile Native**: Android (Google Play `.aab`, API 24–36) and iOS (App Store `.ipa`, iOS 15.0+)

### 1.3 Definitions, Acronyms & Abbreviations

| Term | Definition |
| --- | --- |
| **AABB** | Axis-Aligned Bounding Box used for zero-allocation collision and penetration ray checks. |
| **ATT / IDFA** | Apple App Tracking Transparency / Identifier for Advertisers. |
| **CT / T** | Counter-Terrorist (*Police Dogs*) and Terrorist (*Robber Cats*) playable factions. |
| **C4** | Plantable/defusable explosive objective in Bomb Defusal mode. |
| **GDPR / UMP** | General Data Protection Regulation / Google User Messaging Platform consent framework. |
| **HUD** | Heads-Up Display overlaid via `CanvasLayer`. |
| **LOS** | Line of Sight between combatants. |
| **NFR** | Non-Functional Requirement. |
| **VM** | First-person 3D weapon ViewModel mounted to the player camera. |

### 1.4 References
- [Software Design Document (SDD)](../02-architecture-design/sdd.md)
- [Architecture Decision Records (ADR)](../02-architecture-design/adr.md)
- [Game Data Reference](../04-reference/game-data-reference.md)
- [Controls, Configuration & API Reference](../04-reference/controls-config-api.md)
- [Release & Operations Runbook](../05-operations-history/release-runbook.md)

---

## 2. Overall Description

### 2.1 Product Perspective
CS Cat Dog is a standalone client application with zero game-server backend dependencies. All simulation, bot logic, rendering, procedural asset generation, audio synthesis, and local settings persistence run on-device. The sole external network integration is **Google AdMob** (Android/iOS only) via the Poing Studios AdMob plugin (`v5.1.0`) for opt-in Rewarded video ads, rate-limited Game Over Interstitials, and UMP/GDPR privacy consent.

### 2.2 User Classes & Characteristics

| Persona | Platform | Primary Goals |
| --- | --- | --- |
| **Desktop FPS Player** | macOS / Windows / Linux / Desktop Web | Precision mouse aim (Pointer Lock), recoil/spread mastery, keyboard weapon/grenade control, high-FPS tactical rounds. |
| **Mobile FPS Player** | Android / iOS / Mobile Web | Ergonomic multi-touch joycon & customizable HUD layout, Safe Area clearance (Dynamic Island / Home Indicator), instant offline play. |
| **Developer / Maintainer** | Local workstation | Fast iteration in Godot 4.7.2, headless automated regression testing, clean multi-platform export pipelines. |

### 2.3 Operating Environment
- **Landscape Orientation Only**: Reference viewport `1280×720`, stretch mode `canvas_items`, aspect `expand`, handheld orientation `sensor_landscape` (`6`).
- **Renderer**: `GL Compatibility` across desktop, mobile, and WebGL for maximum GPU compatibility.
- **Persistence**: Local configuration stored at `user://settings.cfg` (no cloud database or user accounts).

### 2.4 Design & Implementation Constraints
- **CON-01 (No Raw `BoxMesh` on Character/Weapon Models)**: All 10 first-person weapon viewmodels, dropped world weapons, and bot rigs must be built exclusively from smooth/rounded procedural meshes (`0` raw `BoxMesh` primitives).
- **CON-02 (Sharp-Corner Tactical UI)**: All `GameUI` panels, buttons, progress bars, and sliders must enforce `0px` corner radius (`StyleBoxFlat`) for a crisp tactical aesthetic.
- **CON-03 (Static Web Hosting Compatibility)**: Web exports must disable `thread_support` and exclude `addons/` so builds deploy on static hosts (e.g., GitHub Pages) without `Cross-Origin-Opener-Policy` / `Cross-Origin-Embedder-Policy` headers.
- **CON-04 (Ad Policy Safety)**: Banner ads are prohibited. Debug builds must always route through Google `TEST_IDS`; production release builds use `PROD_IDS` with UMP consent gating and `MAX_AD_CONTENT_RATING = "T"`.
- **CON-05 (Single Source of App Metadata)**: App identity (`name`, `version`, `developer`, `website`, `privacy_policy_path`, `support_email`) is configured solely in `project.godot` and read via `AppInfo`.

---

## 3. Functional Requirements (FR)

### 3.1 Match Flow, Game Modes & Factions
- **FR-01 (Match Lifecycle)**: The system shall manage four explicit phases: `TITLE`, `PLAYING`, `PAUSED`, and `GAMEOVER`.
- **FR-02 (Round Structure)**: Each match shall run up to `5` rounds (`MAX_ROUNDS = 5`). Each round shall begin with a `3.0s` tactical freeze countdown (`3 → 2 → 1 → LET'S GO!`) during which movement, firing, and grenade charging are locked while camera rotation remains enabled.
- **FR-03 (Faction Selection)**: Players shall choose between **Police Dogs (`CT`)** (starting primary: `M4A1-S`) and **Robber Cats (`T`)** (starting primary: `AK-47`), with matching character silhouettes, first-person arm/glove themes, shadow rigs, and faction voice announcers.
- **FR-04 (Scalable Squad Sizes)**: Players shall configure balanced squad sizes up to `10v10` (`MAX_TEAM_SIZE = 10`, spawning up to 9 allied bots + 10 enemy bots = 19 active bots).
- **FR-05 (Maps & Modes)**: The system shall provide `6` selectable maps split into:
  - **Bomb Defusal (`BOMB`)**: *Dust Sector*, *Cargo Dock*, *Old Citadel* (each with Sites A & B).
  - **Team Battle (`TEAM_BATTLE`)**: *Snow Outpost*, *Killhouse Warehouse*, *Night Refinery*.
- **FR-06 (Bomb Defusal Mechanics)**: On `BOMB` maps, `T` players/bots may plant C4 within a bomb site (`3.0s` hold), starting a `35.0s` fuse countdown with escalating beep audio and radar pulse. `CT` players/bots within `2.8m` may hold to defuse (`4.0s`). Round outcomes shall resolve cleanly on C4 defusal (CT win), detonation (T win), or team elimination (while respecting an already-planted C4).
- **FR-07 (Spectator & Skip Round)**: When the player is eliminated while at least one allied bot survives, the camera shall transition into Spectator mode following a living ally, and provide a `SKIP ROUND` (`[SPACE]` / touch button) action to immediately resolve the round without leaving fire input stuck into the next round.

### 3.2 Arsenal, Ballistics & Combat
- **FR-08 (10-Weapon Arsenal)**: The system shall support 10 distinct weapons across 5 inventory slots:
  - Slot 1 (Primary): `AK-47`, `M4A1-S`, `AWP`, `P90`, `Nova`
  - Slot 2 (Sidearm): `USP-S`, `Desert Eagle`
  - Slot 3 (Melee): `Karambit` (`+15%` sprint multiplier)
  - Slot 4/5 (Utility): `HE Grenade` (max 2), `Flashbang` (max 2)
- **FR-09 (Weapon Draw & Reload)**: Switching or purchasing a weapon shall trigger a weapon-specific `equip_time` procedural draw animation and audio; firing and scoping shall remain locked until draw completion.
- **FR-10 (Ballistics & Penetration)**: Shot resolution shall compute region multipliers (`HEAD`, `CHEST`, `LIMB`), category distance falloff, wall penetration attenuation across penetrable cover (crates, sandbags, barrels), and armor/helmet absorption.
- **FR-11 (Recoil, Dynamic Spread & AWP Precision)**:
  - Each weapon shall follow a deterministic burst recoil pattern (`GameRules.get_recoil_for_shot`).
  - Dynamic spread shall scale with horizontal speed, airborne state, crouch state (`×0.72`), scope state, and recoil bloom.
  - Camera transform shall synchronize *before* raycasting on the same physics tick.
  - Scoped stationary/crouched AWP shots (`horiz_speed < 0.35 m/s`) shall suppress walk-bob and recoil pre-deflection for pinpoint accuracy, immediately unscope on fire, cycle the bolt, and auto-rescope upon bolt completion.
- **FR-12 (Hold-to-Charge Grenades)**: Holding `G` / `F` (desktop), `LMB` on slots `4`/`5`, or the touch `HE`/`Flash` buttons shall charge throw power over `0.90s`, linearly scaling launch speed (`14.5 → 31.5 m/s`), upward loft (`3.2 → 6.2 m/s`), and fuse duration (HE `1.45s → 2.05s`; Flash `1.20s → 1.75s`). Switching slots or right-clicking shall cancel charge without consuming the grenade.
- **FR-13 (Dropped Weapons & Swap Pickup)**: Eliminated bots shall immediately disable hitboxes/lasers, spawn their 3D weapon pickup on the ground (with ammo), and remove their corpse after `0.25s`. Players within `2.6m` shall receive a compact bottom-left swap prompt (`[E]` desktop / touch Pickup icon) to swap into the matching slot and drop their previous weapon.
- **FR-14 (Kill Streak & Multi-Kill Feedback)**: Consecutive player eliminations within `6.0s` (`MULTI_KILL_WINDOW`) shall drive a 5-point star `KillBadgeControl` (`1` arm silent; `2` = DOUBLE KILL, `3` = TRIPLE KILL, `4` = MULTI KILL, `5` = ULTRA KILL, `6+` = UNSTOPPABLE) paired with faction announcer voice lines. Allied bot kills shall not advance the player's streak.

### 3.3 Economy & Tactical Armory
- **FR-15 (Economy Rules)**: Players start each match with `$3,500` (plus any queued next-match rewarded ad bonus, capped at `$16,000`). Eliminations grant weapon-specific kill rewards (`$100` AWP to `$1,500` Karambit); round ends grant `$3,250` on win or `$1,900` on loss.
- **FR-16 (Buy Menu Validation)**: The Tactical Armory (`B` or HUD `BUY` button) shall validate funds, duplicate equipped weapons, max grenade capacities (`2` each), and Kevlar+Helmet upgrades (`$1,000` new, `$350` helmet/repair refill when armor `> 0`, blocked when full).

### 3.4 Bot Behavior
- **FR-17 (Bot State Machine)**: Bots shall transition across `PATROL`, `INVESTIGATE`, `ENGAGE`, `TAKE_COVER`, `FLANK`, `RELOAD`, `BLINDED`, and `KO` based on HP, ammo, flashblind timer, LOS, sound memory window, cover availability, archetype (`ENTRY`, `ANCHOR`, `SNIPER`), and difficulty (`RECRUIT`, `TACTICAL`, `ELITE`).
- **FR-18 (Bot Equipment & Team Coordination)**: Bots shall carry faction-appropriate weapons (`M4A1-S`/`P90`/`AWP` for CT; `AK-47`/`P90`/`AWP` for T), react to player footsteps within `12.0m`, and execute team-vs-team engagements as well as bomb site navigation.

### 3.5 Controls, HUD & Customization
- **FR-19 (Desktop & macOS Input)**: Support Pointer Lock mouse aim, arrow-key fallback look, `WASD` movement, `Shift` silent walk, `Ctrl`/`C` crouch, `Space` jump, `LMB` fire, `RMB` scope, `R` reload, `1`–`5` slots, `G`/`F` grenades, `E` pickup/bomb, `B` buy menu, `M` mute, `Esc`/`P` pause. On macOS, `Ctrl + Click` remapped by the OS to `MOUSE_BUTTON_RIGHT` shall be treated as primary fire while preserving unmodified `RMB` for scoping.
- **FR-20 (Multi-Touch & Joycon Layout Editor)**: Support `auto` / `on` / `off` touch mode with strict left/right finger separation, independent per-finger tracking, suppression of synthetic mobile browser mouse events, and a **pre-match Mobile-Only Joycon Layout Editor** allowing players to drag, resize (`0.60×–1.60×`), adjust opacity (`0.25–1.00`), save, cancel, or reset all 10 touch controls (`joystick`, `fire`, `jump`, `crouch`, `reload`, `scope`, `pickup`, `bomb`, `he`, `flash`).
- **FR-21 (Camera Settings & Persistence)**: Provide live camera sensitivity (`0.25–3.00`) and Invert Mouse X/Y toggles in both Title Settings and Pause Modal, persisted to `user://settings.cfg`.
- **FR-22 (Bilingual UI)**: Support live switching between Vietnamese (`vi`, default) and English (`en`) across all screens, weapon hints, HUD banners, and modals, hiding desktop key hints (`[B]`, `[Esc]`, `[1]`–`[5]`, `[E]`, `RMB`) whenever touch mode is active.

### 3.6 Monetization & Privacy
- **FR-23 (Opt-in Rewarded Ads)**: Provide `WATCH AD · +$1500` in the Tactical Armory (immediate cash grant) and `WATCH AD · +$1500 NEXT MATCH` on the Game Over screen (once per match, queued for next match start).
- **FR-24 (Controlled Interstitials)**: Trigger interstitial ads *only* on `Play Again` or `Main Menu` from `GAMEOVER`, subject to `120s` session grace period, `180s` minimum interval, and maximum `6` per session.
- **FR-25 (Privacy & Consent)**: Request UMP/GDPR consent prior to AdMob SDK initialization, expose a Privacy Policy button, and surface `AD PRIVACY OPTIONS` whenever `privacy_options_required()` returns `true`. Automatically mute game audio during full-screen ad playback.

---

## 4. Non-Functional Requirements (NFR)

| ID | Category | Requirement | Verification Method |
| --- | --- | --- | --- |
| **NFR-01** | **Performance (Zero-Thrash)** | Zero heap allocations inside `GameRules.intersect_segment_aabb()`; cached `StyleBoxFlat` instances in `GameUI`; dirty-checked `CrosshairControl` & `Killfeed`; throttled bot LOS (`0.08s`) and cover scans (`0.30s`); pooled tracers (`24`) and particles (`96` `MultiMesh` with active-count skip). | Automated test (`_btn_style_cache` stability) & code inspection. |
| **NFR-02** | **Footprint & Portability** | Zero third-party 3D model/texture packs; procedural geometry, textures, icons, and 22 WAV SFX synthesized in memory; only 12 small faction voice WAVs + 2 TTF fonts + baked store icons bundled. | Repository audit & Web export size check. |
| **NFR-03** | **Mobile Ergonomics & Safe Area** | All screens (Title, HUD, Buy Menu, Pause, Game Over, TouchControls) must dynamically respect iOS/Android Display Safe Area insets (Dynamic Island & Home Indicator) across both Landscape Left and Landscape Right orientations. | Automated Safe Area assertions in `tests/run_tests.gd` (`1560×720` iPhone 15/16 Pro profile). |
| **NFR-04** | **Lifecycle Resilience** | Backgrounding or focus loss during active combat must auto-pause and cancel grenade charges/virtual inputs; focus loss while Buy Menu is open (e.g., Rewarded Ad overlay) must preserve Buy Menu state. | Automated `NOTIFICATION_APPLICATION_PAUSED` / `FOCUS_OUT` tests. |
| **NFR-05** | **Testability** | Core math, bot logic, economy, multi-touch math, iOS Safe Area, 6 maps, bomb defusal, kill streaks, sharp-corner UI, Joycon editor, and release asset compliance must pass headlessly in CI/local CLI (`344` assertions). | `Godot --headless --script res://tests/run_tests.gd` exit code `0`. |
| **NFR-06** | **Security & Privacy** | No PII transmitted by game code; local settings isolated to `user://settings.cfg`; `export_presets.cfg` declares accurate Apple App Privacy (`PrivacyInfo.xcprivacy`) and `ITSAppUsesNonExemptEncryption=false`; no `.env` secrets committed. | Automated release config assertions & store audit. |

---

## 5. Requirements Traceability Matrix

| Requirement Group | Primary Code Modules | Automated Test Coverage (`tests/run_tests.gd`) |
| --- | --- | --- |
| **FR-01 – FR-07** (Match, Modes, 6 Maps, Bomb, Spectator) | `FpsGameController.gd`, `MapData.gd`, `ArenaBuilder.gd` | Sections 5, 6, 7, 8, 11 |
| **FR-08 – FR-14** (Weapons, Ballistics, Grenades, Pickups, Streaks) | `GameTypes.gd`, `GameRules.gd`, `FpsGameController.gd`, `KillBadgeControl.gd`, `ProceduralModels.gd` | `_test_ak47_headshots`..`_test_segment_aabb`, AWP/Grenade/Pickup/Streak/Equip tests |
| **FR-15 – FR-16** (Economy & Armory) | `GameRules.gd`, `FpsGameController.gd`, `GameUI.gd`, `WeaponIcons.gd` | `_test_buy_economy`, `_test_weapon_icons`, match buy tests |
| **FR-17 – FR-18** (Bot Behavior) | `GameRules.gd`, `FpsGameController.gd`, `MapData.gd` | `_test_bot_utility_ai`, squad spawning & freeze tests |
| **FR-19 – FR-22** (Controls, Joycon Editor, Settings, i18n) | `TouchControls.gd`, `GameUI.gd`, `Localization.gd`, `FpsGameController.gd` | `_test_localization_vi_en`, `_test_touch_joycon_math_and_controls`, macOS Ctrl+Click, Sections 2, 10, 12, 13 |
| **FR-23 – FR-25** (AdMob & Privacy) | `ad_manager.gd`, `app_info.gd`, `GameUI.gd`, `TacticalAudio.gd` | `_test_admob_and_release_config`, Rewarded & Interstitial tests |
