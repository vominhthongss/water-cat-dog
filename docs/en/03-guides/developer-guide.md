# Developer Guide — CS Cat Dog

> **Framework**: Diátaxis (Tutorials & How-To Guides)  
> **Engine**: Godot 4.7.2 (`GL Compatibility`)  
> **Language**: English | [Tiếng Việt](../../vi/03-guides/developer-guide.md)

---

## 1. Prerequisites & Environment Setup

### Required Tools

- **Godot Engine 4.7.2** (standard GDScript build; `.NET` not required)
- **Git**
- Optional (for mobile releases):
  - **Android**: JDK 17, Android SDK (API 24–36), Godot 4.7.2 Export Templates, `adb`
  - **iOS**: macOS with Xcode 26+ / iOS 26 SDK, Apple Developer Team ID
  - **Local Web Testing**: Python 3 (`python3 -m http.server`)

### Opening & Running the Project

1. Clone the repository and open `project.godot` in Godot 4.7.2.
2. Verify **Project → Project Settings → Autoload** has:
   - `TacticalAudio` → `res://scripts/audio/TacticalAudio.gd`
   - `AdManager` → `res://scripts/autoload/ad_manager.gd`
3. Press **F5** (Play Project) to launch `scenes/Main.tscn`.

> **Note**: On Desktop/Editor runs, `AdManager` automatically enters safe debug/simulation mode (`AdManagerNode.use_test_ids() == true`), simulating Rewarded ads with a 1.2s overlay so you can test the `+$1500` cash flow without a mobile device.

---

## 2. Running the Automated Headless Test Suite

CS Cat Dog ships with a comprehensive headless test suite (`tests/run_tests.gd`, **344 assertions**) covering ballistics, recoil, dynamic spread, AABB physics, bot state machine, bilingual localization, procedural icons, AdMob & release asset config, multi-touch math, macOS `Ctrl+Click`, AWP bolt-rescope, hold-to-charge grenades, bot weapon drops/pickups, iOS Safe Area, 6 maps, 10v10 factions, Bomb Defusal, kill badges, 3s freeze countdown, sharp-corner UI, and the Joycon Layout Editor.

Run on macOS:

```bash
HOME=/tmp/godot_home /Applications/Godot.app/Contents/MacOS/Godot \
  --headless --path /Users/minhthong/code/water-cat-dog \
  --script res://tests/run_tests.gd
```

Expected final output:

```text
=== RESULTS: 344 passed, 0 failed ===
```

> **Tip**: Setting `HOME=/tmp/godot_home` isolates `user://settings.cfg` so test runs never overwrite your personal editor settings.

---

## 3. Project Layout Overview

```text
water-cat-dog/
├── project.godot                # Engine config, input map, [app_info], [admob], autoloads
├── export_presets.cfg           # Android (.aab), iOS (.ipa), Web (HTML5) presets
├── scenes/Main.tscn             # Single entry scene (FpsGameController + GameUI)
├── scripts/
│   ├── core/                    # Pure RefCounted logic: GameTypes, GameRules, MapData, Localization
│   ├── game/                    # FpsGameController (60Hz simulation loop)
│   ├── models/                  # ProceduralModels (rounded meshes, rigs, VMs, pickups, C4)
│   ├── world/                   # ProceduralTextures, ArenaBuilder (6 themed arenas)
│   ├── ui/                      # GameUI, TouchControls, CrosshairControl, RadarControl, KillBadgeControl, WeaponIcons
│   ├── audio/                   # TacticalAudioManager (22 procedural WAVs + 12 voice clips)
│   ├── autoload/                # AdManagerNode (dynamic Poing Studios AdMob v5.1.0 wrapper)
│   └── util/                    # AppInfo (single-source metadata reader)
├── assets/
│   ├── audio/voices/            # 12 CT/T announcer WAV files
│   ├── fonts/                   # ui_font.ttf, ui_font_bold.ttf
│   └── icons/                   # App, Adaptive, App Store, and Splash PNGs
├── addons/                      # AdMob v5.1.0 + GMPShared (stripped on Web export)
├── store/                       # Store icon, feature graphic, store listing, privacy policy, app-ads.txt
├── tools/bake_store_icons.gd    # Headless SVG -> PNG asset baker
└── tests/run_tests.gd           # 344-assertion headless test suite
```

---

## 4. Common Engineering How-Tos

### 4.1 How to Regenerate App & Store Icons

If you update the brand emblem SVG in `tools/bake_store_icons.gd`, re-bake all 9 PNG assets headlessly:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script res://tools/bake_store_icons.gd
```

This regenerates:

- `assets/icons/ios_appstore_1024.png` (strictly `RGB8`, **no alpha** — required by App Store Connect)
- `assets/icons/icon_1024.png`, `icon_192.png`, `logo_splash.png`
- `assets/icons/adaptive_foreground_432.png`, `adaptive_background_432.png`, `adaptive_monochrome_432.png`
- `store/play_store_icon_512.png`, `store/feature_graphic_1024x500.png`

### 4.2 How to Add a New Weapon

1. **Define specs** in `scripts/core/GameTypes.gd`: add the weapon ID to `ALL_WEAPON_IDS` (and `BUYABLE_WEAPON_IDS` if purchasable) and add its entry to `WEAPONS` (slot, price, damage, headshot/armor/wall multipliers, RPM, recoil pattern, equip time).
2. **Build 3D viewmodel & ground pickup** in `scripts/models/ProceduralModels.gd` (`build_view_model()` and `build_world_weapon_pickup()`). Follow **CON-01**: use only rounded/curved helpers (`_add_rbox`, `_add_cyl`, `_add_capsule`, `_add_spline_tube`, etc.) — **0 raw `BoxMesh`** — and attach both 5-finger hands (`right_hand`, `left_hand`).
3. **Add Buy Menu thumbnail** in `scripts/ui/WeaponIcons.gd` (`_svg_for_item()`).
4. **Add SFX mapping** in `scripts/audio/TacticalAudio.gd` (`play_gunshot()` and `play_weapon_draw()`).
5. **Add bilingual hints/names** in `scripts/core/Localization.gd` (`hint_<id>`, optional `name_<id>`) for both `"en"` and `"vi"`.
6. **Add test coverage** in `tests/run_tests.gd` and run the headless suite.

### 4.3 How to Add a New Map

1. Register the new `map_id` in `MapData.MAP_ORDER` (`scripts/core/MapData.gd`).
2. Populate `_maps_cache[map_id]` inside `MapData._ensure_maps()` with:
   - `mode` (`GameTypes.MapMode.BOMB` or `TEAM_BATTLE`)
   - `half_size`, `props`, `cover_spots`
   - `ct_spawns` and `t_spawns` (**must provide 10 spawns each** for 10v10 support)
   - `bomb_sites` (2 sites `A` and `B` for `BOMB`, or `[]` for `TEAM_BATTLE`)
   - `theme` (sky, fog, sun, floor texture, tints, landmark, `radar_bg`)
3. Optionally add a custom architectural landmark branch in `scripts/world/ArenaBuilder.gd`.
4. Add `"map_<id>"` translations to both `"en"` and `"vi"` tables in `scripts/core/Localization.gd`.
5. Update map count assertions in `tests/run_tests.gd` if the total map count changes.

### 4.4 How to Add or Update UI Strings (Localization)

1. Add the key to **both** `STRINGS["en"]` and `STRINGS["vi"]` in `scripts/core/Localization.gd`.
2. Avoid Unicode glyphs unsupported by `assets/fonts/ui_font.ttf` (e.g., do not use `▶` U+25B6 in buttons).
3. If the string contains desktop shortcuts (`[B]`, `[Esc]`, `[E]`, `RMB`), provide a `_touch` counterpart and select it based on `is_touch_controls_active()` in `GameUI.gd`.

### 4.5 How to Build & Test Web Locally

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-release "Web" build/web/index.html
cd build/web && python3 -m http.server 8000
```

Open `http://localhost:8000/index.html` in a desktop or mobile browser.

---

## 5. Coding Standards & Checklist Before Committing

- Keep domain math pure and allocation-free in `scripts/core/`.
- Enforce `0px` corner radius via `GameUI._style_box()` / `_style_button()` / `_style_progress_bar()` / `_style_slider()`.
- Never add raw `BoxMesh` nodes inside `ProceduralModels.gd` character/weapon hierarchies.
- Never commit real keystores, `.env` files, or accidentally click real AdMob ads on development devices.
- Run `tests/run_tests.gd` and confirm `0 failed` before opening a PR or exporting a release build.

---

## Related Guides

- [AdMob Integration Guide (A–Z)](./admob-setup.md)
- [Player User Guide](./user-guide.md)
- [Release & Operations Runbook](../05-operations-history/release-runbook.md)
