# Release & Operations Runbook — Water Cat Dog

> **Scope**: Production release checklists for Web (HTML5), Android (Google Play `.aab`), and iOS (App Store `.ipa`), plus legal/ad compliance & diagnostics.  
> **Single Source of Metadata**: `project.godot` (`[application]` & `[app_info]`), `export_presets.cfg`, `scripts/autoload/ad_manager.gd`  
> **Language**: English | [Tiếng Việt](../../vi/05-operations-history/release-runbook.md)

---

## 1. Pre-Release Gate (All Platforms)

Before cutting any release artifact:

- [ ] **Automated Test Suite**: Run headless tests and verify `0 failed`:
  ```bash
  HOME=/tmp/godot_home /Applications/Godot.app/Contents/MacOS/Godot \
    --headless --path /Users/minhthong/code/water-cat-dog \
    --script res://tests/run_tests.gd
  ```
- [ ] **Version Bump**: Update `application/config/version` in `project.godot` AND platform version fields in `export_presets.cfg`:
  - Android: `version/code` (increment integer) & `version/name`
  - iOS: `application/version` (build integer) & `application/short_version`
- [ ] **Store Assets**: Confirm all icons and graphics in `assets/icons/` and `store/` are current (re-bake via `tools/bake_store_icons.gd` if branding changed).
- [ ] **Package / Bundle ID Lock**: `com.donutbitestudio.watercatdog` in `export_presets.cfg` (**immutable once published on Google Play / App Store**).

---

## 2. Production AdMob & Privacy Compliance Gate (Mobile Only)

- [ ] Replace sample Android & iOS **App IDs** (`~`) in `project.godot` under `[admob]`.
- [ ] Replace sample Android & iOS **Ad Unit IDs** (`/`, `interstitial` & `rewarded`) in `PROD_IDS` inside `scripts/autoload/ad_manager.gd`.
- [ ] Confirm `const FORCE_TEST_IDS: bool = false` in `scripts/autoload/ad_manager.gd`.
- [ ] Verify live `https://donutbitestudio.com/app-ads.txt` contains:
  ```text
  google.com, pub-4353954491556133, DIRECT, f08c47fec0942fa0
  ```
- [ ] Verify live Privacy Policy at `https://donutbitestudio.com/water-cat-dog/policy.html` (template in `store/privacy_policy_template.md`).
- [ ] Verify **GDPR** (Android + iOS) and **IDFA explainer** (iOS) messages are **Published** in **AdMob → Privacy & messaging**.

---

## 3. Web Release (`build/web/index.html`)

The `Web` preset in `export_presets.cfg` strips `addons/*`, `tests/*`, `tools/*`, `store/*`, `docs/*`, `build/*`, `*.md`, disables `thread_support` (compatible with GitHub Pages and standard static CDNs without COOP/COEP headers), and injects mobile viewport + `touch-action: none` + canvas contextmenu suppression.

### Build & Smoke Test

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-release "Web" build/web/index.html
cd build/web && python3 -m http.server 8000
```

Verify at `http://localhost:8000/index.html`:

- [ ] Desktop browser: Pointer Lock works on arena click, audio unlocks on interaction, all 6 maps switch cleanly.
- [ ] Mobile browser (Safari iOS / Chrome Android): Touch Joycon activates automatically (`auto`), pinch-zoom/scroll is locked, no ghost mouse fire on touch, Joycon Editor saves and persists across page reloads.

---

## 4. Android / Google Play Release (`build/android/CSCatDog.aab`)

### Pre-Configured Preset Details (`export_presets.cfg` → `preset.0`)

- Gradle Build (`export_format=1` → `.aab`), `min_sdk=24`, `target_sdk=36`
- ABIs: `armeabi-v7a` + `arm64-v8a`
- Package: `com.donutbitestudio.watercatdog`, `app_category=2` (Game), `screen/immersive_mode=true`
- Permissions: `INTERNET`, `ACCESS_NETWORK_STATE`, `VIBRATE`
- Icons: `icon_192.png` + 432×432 Adaptive Foreground / Background / Monochrome (`assets/icons/`)

### Release Steps

- [ ] Install Godot 4.7.2 Export Templates and configure **Android SDK Path** + **JDK 17 Path** in Godot Editor Settings.
- [ ] Run **Project → Install Android Build Template…** (populates `android/build/`, ignored by git).
- [ ] Generate/locate your release keystore **outside the repository** (e.g., `~/keystores/cscatdog-release.keystore`) and configure it in **Project → Export → Android → Keystore → Release**.
- [ ] Side-load a **Debug `.apk`** on a physical Android device and verify:
  - Rewarded `+$1500` (Buy Menu & Game Over) and Game Over Interstitial display the **Test Ad** label.
  - Game audio mutes during full-screen ads and resumes cleanly afterward.
  - Monitor via `adb logcat -s godot poing-godot-admob`.
- [ ] Export Release `.aab` (**uncheck _Export With Debug_**) → `build/android/CSCatDog.aab`.
- [ ] Upload to **Google Play Console**:
  - App icon `512×512`: `store/play_store_icon_512.png`
  - Feature graphic `1024×500`: `store/feature_graphic_1024x500.png`
  - Bilingual store copy: `store/store_listing.md`
  - **App Content**: declare _Yes, my app contains ads_, Privacy Policy URL, AdMob Data Safety disclosures, Target Audience (13+ / not directed at children under 13).
  - For new personal developer accounts: complete **Closed Testing** (minimum 12 testers opted in for 14 continuous days) before Production rollout.

---

## 5. iOS / App Store Release (`build/ios/CSCatDog.ipa`)

### Pre-Configured Preset Details (`export_presets.cfg` → `preset.1`)

- Architecture: `arm64`, `min_ios_version=15.0` (matches AdMob Swift Package Manager requirement), `bundle_identifier="com.donutbitestudio.watercatdog"`
- Info.plist keys: `CFBundleDisplayName="Water Cat Dog"`, `ITSAppUsesNonExemptEncryption=false`, `UIRequiresFullScreen=true`, bilingual `NSUserTrackingUsageDescription`
- System gesture & UX compliance: `suppress_ui_gesture=true`, full Safe Area clearance for Dynamic Island + Home Indicator across all screens, auto-pause on `NOTIFICATION_APPLICATION_PAUSED` / `FOCUS_OUT`
- Privacy & Attribution: `PrivacyInfo.xcprivacy` data types declared for AdMob + `SKAdNetworkItems` injected by plugin
- App Icon `1024×1024` RGB8 (no alpha): `assets/icons/ios_appstore_1024.png` + Launch Storyboard `assets/icons/logo_splash.png`

### Release Steps

- [ ] Enter your 10-character **App Store Team ID** in **Project → Export → iOS**.
- [ ] Build on macOS with **Xcode 26+ / iOS 26 SDK** (required by Apple App Store from April 28, 2026).
- [ ] Export the Xcode project from Godot → open `.xcodeproj` in **Xcode** → enable **Automatically manage signing** with your Apple Team.
- [ ] Test on a physical iPhone in **both Landscape Left and Landscape Right**:
  - Verify Dynamic Island never overlaps Radar/HUD and Home Indicator never overlaps touch buttons/slots.
  - Verify ATT/IDFA prompt, UMP consent flow, and **Test Ad** playback.
  - Verify backgrounding / incoming call pauses active combat cleanly (while returning from a Buy Menu Rewarded Ad keeps Buy Menu open).
- [ ] Select destination **Any iOS Device (arm64)** → **Product → Archive** → **Distribute App → App Store Connect**.
- [ ] In **App Store Connect**: capture 6.9" iPhone screenshots (+ 13" iPad screenshots if keeping `targeted_device_family=2`), set **Age Rating (12+)**, match **App Privacy** disclosures to AdMob, validate via **TestFlight**, and **Submit for Review**.

---

## 6. Operational Monitoring & Rollback Checklist

- **Android Crash / Ad Diagnostics**: `adb logcat -s godot poing-godot-admob AndroidRuntime`
- **Emergency Ad Kill Switch / Testing Fallback**: If an ad unit ID misbehaves in staging, verify `PROD_IDS` formatting (`~` vs `/`) and test with `FORCE_TEST_IDS = true` in a fresh internal track build before re-promoting.
- **Web Rollback**: Redeploy the previous git commit's `build/web/` artifact to your static host.
