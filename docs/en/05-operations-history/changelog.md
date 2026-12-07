# Changelog — CS Cat Dog

All notable changes to **CS Cat Dog // Tactical Bot FPS** are documented in this file.  
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

> **Language**: English | [Tiếng Việt](../../vi/05-operations-history/changelog.md)

---

## [1.0.0] — 2026-11-29

### Added
- **6 Playable Arenas across 2 Game Modes** (`MapData.gd`, `ArenaBuilder.gd`):
  - *Bomb Defusal*: Dust Sector, Cargo Dock, Old Citadel (Sites A & B, C4 plant/defuse/detonation mechanics, radar pulse, escalating beep audio).
  - *Team Battle*: Snow Outpost, Killhouse Warehouse (compact CQB), Night Refinery.
- **Playable Factions & Up to 10v10 Squads**:
  - **Police Dogs (`CT`)** and **Robber Cats (`T`)** with distinct sculpted species ears, articulated knees/shoes/tails, 5-finger hands, team-themed first-person viewmodels, and `SHADOWS_ONLY` player shadow rigs.
  - Balanced team scaling up to `10v10` (19 active bots).
- **Tactical Combat & Arsenal (10 Weapons)**:
  - `AK-47`, `M4A1-S`, `AWP`, `P90`, `Nova`, `Desert Eagle`, `USP-S`, `Karambit`, `HE Grenade`, `Flashbang`.
  - Ballistics with hit-region multipliers, category distance falloff, penetrable cover wallbangs, armor/helmet absorption, deterministic recoil patterns, and dynamic spread.
  - Weapon equip draw delays, procedural raise/rack animations, and AWP bolt-action unscope → cycle → auto-rescope flow.
  - Hold-to-charge grenades (`0.90s` charge scaling throw velocity, loft, and fuse) with safe cancel.
  - Bot elimination weapon drops with ground pickup/swap (`E` / touch button) and rapid `0.25s` corpse cleanup.
- **Tactical Round Loop, Streaks & Audio**:
  - `3.0s` number-only round freeze countdown (`3 → 2 → 1 → LET'S GO!`) locking combat while allowing camera orientation.
  - Spectator mode when eliminated while allies survive, with `[SPACE]` / `SKIP ROUND`.
  - 5-point metallic star `KillBadgeControl` (`1`-arm silent kill, `DOUBLE KILL` through `UNSTOPPABLE` within a `6.0s` window).
  - `TacticalAudioManager` synthesizing 22 procedural WAV sound effects in memory + 12 CT/T faction announcer voice clips (`assets/audio/voices/`).
- **Cross-Platform Controls & Customization**:
  - Desktop Pointer Lock, arrow-key look fallback, and macOS `Ctrl + Click` crouch-fire compatibility.
  - Multi-touch `TouchControls` with strict left/right finger isolation, per-finger delta tracking, synthetic mobile mouse blocking, and **Mobile-Only Pre-Match Joycon Layout Editor** (drag position, resize `0.60–1.60×`, opacity `0.25–1.00`, persisted in `user://settings.cfg`).
  - Camera Sensitivity (`0.25–3.00`) and Invert Mouse X/Y controls in Settings and Pause menus.
  - Full bilingual **Vietnamese (`vi`)** & **English (`en`)** localization with sharp-corner (`0px`) tactical UI and dynamic iOS/Android Safe Area margining.
- **Monetization, Store Assets & Release Readiness**:
  - Dynamic Google AdMob wrapper (`scripts/autoload/ad_manager.gd`, Poing Studios `v5.1.0`) with UMP/GDPR consent, ATT plist declarations, Buy Menu & Game Over opt-in Rewarded `+$1,500`, and paced Game Over Interstitials (no Banner ads).
  - Export presets for **Web** (static-host compatible, no threads), **Android** (`.aab`, API 24–36), and **iOS** (`.ipa`, iOS 15.0+, `PrivacyInfo.xcprivacy`).
  - Headless SVG-to-PNG icon/graphic baker (`tools/bake_store_icons.gd`) and store listing / privacy templates (`store/`).
- **Automated Verification**:
  - Headless test suite (`tests/run_tests.gd`) expanded to **344 assertions** covering rules, physics, bot logic, UI, touch, Safe Area, maps, bomb mode, streaks, Joycon editor, and release compliance.

### Fixed
- Eliminated 1-frame flick-shot lag and pre-shot recoil deflection on scoped stationary AWP shots.
- Fixed auto-fire input sticking across player death while firing + `SKIP ROUND` into the next round.
- Removed unsupported `▶` (U+25B6) Unicode glyph from Deploy Match button text.
- Eliminated runtime UI `StyleBoxFlat` / Killfeed GC thrashing, `intersect_segment_aabb` heap allocations, and `AdManagerNode` listener array leaks.
- Auto-paused active gameplay on mobile app backgrounding/focus loss while preserving Buy Menu state when returning from Rewarded ads.
