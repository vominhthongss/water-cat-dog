# Google AdMob Setup Guide (A–Z) — CS Cat Dog

> **Framework**: Diátaxis (How-To Guide)  
> **Plugin**: Poing Studios AdMob `v5.1.0` (`addons/admob/`, pre-installed for Godot 4.7.2 Android & iOS)  
> **Language**: English | [Tiếng Việt](../../vi/03-guides/admob-setup.md)

---

## Quick Summary — Only 4 Places to Configure in Source Code

| #   | Location                                               | What to Update                                                                |
| --- | ------------------------------------------------------ | ----------------------------------------------------------------------------- |
| 1   | `scripts/autoload/ad_manager.gd`                       | Real Ad Unit IDs in `PROD_IDS` (Android & iOS `interstitial` and `rewarded`). |
| 2   | `project.godot` → `[admob]` (`general/android/app_id`) | Real Android App ID (contains `~`).                                           |
| 3   | `project.godot` → `[admob]` (`general/ios/app_id`)     | Real iOS App ID (contains `~`).                                               |
| 4   | `project.godot` → `[app_info]`                         | `website` + `privacy_policy_path` pointing to your live Privacy Policy page.  |

> **Pre-installed Plugin**: `addons/admob/` (`v5.1.0`) and `addons/GMPShared/` are already bundled with Android and iOS binaries. Do not reinstall.

---

## 1. Ad Architecture Overview

**Banner ads are intentionally excluded** to protect landscape FPS gameplay (no obscured HUD/touch controls, no accidental Invalid Traffic clicks, and lower WebView RAM usage on entry-level phones).

| #   | Format                       | Placement                                                    | Behavior & Pacing                                                                                                                                                                                   |
| --- | ---------------------------- | ------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 1   | **Rewarded** (Primary)       | **WATCH AD · +$1500** button in Tactical Armory (`Buy Menu`) | User opt-in. On reward completion, calls `game.grant_ad_bonus_cash(1500)` (capped at `$16,000`) and displays confirmation toast.                                                                    |
| 2   | **Rewarded** (Primary)       | **WATCH AD · +$1500 NEXT MATCH** button on `GAMEOVER` screen | User opt-in (max 1 per Game Over screen). Calls `game.queue_next_match_bonus_cash(1500)` for the next match start.                                                                                  |
| 3   | **Interstitial** (Secondary) | **Play Again** / **Main Menu** transition from `GAMEOVER`    | Triggered only on natural post-match actions — **never mid-round**. Pacing limits: `INTERSTITIAL_SESSION_GRACE = 120.0s`, `INTERSTITIAL_MIN_INTERVAL = 180.0s`, `INTERSTITIAL_MAX_PER_SESSION = 6`. |
| 4   | **Consent (UMP/GDPR) + ATT** | Startup + **AD PRIVACY OPTIONS** button on Title & Pause     | Requests consent before `MobileAds.initialize()`. Privacy options button only appears when `privacy_options_required() == true` (e.g., EEA/UK users).                                               |

Additional safety behaviors implemented in `scripts/autoload/ad_manager.gd`:

- `MAX_AD_CONTENT_RATING = "T"` applied via `RequestConfiguration`.
- `TacticalAudio.set_ad_mute(true)` mutes all SFX/voice automatically when a full-screen ad opens and restores audio upon dismissal.
- `set_ads_removed(true)` persists `[ads] removed=true` in `user://settings.cfg` and destroys pending interstitials (ready for future Remove-Ads IAP).

---

## 2. Test Mode vs. Release Mode

`AdManagerNode.use_test_ids()` evaluates `FORCE_TEST_IDS or OS.is_debug_build()`:

- **Godot Editor / Export With Debug**: Automatically uses Google's official `TEST_IDS` displaying the **Test Ad** badge. Safe for development and QA.
- **Release Build** (_Export With Debug_ unchecked): Automatically uses `PROD_IDS`.
- **Internal Release Testing (e.g., TestFlight / Closed Track)**: Temporarily set `const FORCE_TEST_IDS: bool = true` in `scripts/autoload/ad_manager.gd`, then **set back to `false`** before submitting to Google Play / App Store production.
- **Web Build**: The `Web` export preset strips `addons/*`. Because `ad_manager.gd` loads AdMob classes dynamically via `ProjectSettings.get_global_class_list()`, Web builds compile and run cleanly with zero errors.

---

## 3. Creating Apps & Ad Units in Google AdMob Console

1. Sign in to [https://admob.google.com](https://admob.google.com) → **Apps → Add app**:
   - Create an **Android** app (`CS Cat Dog`) → copy the **Android App ID** (`ca-app-pub-XXXX~YYYY`).
   - Create an **iOS** app (`CS Cat Dog`) → copy the **iOS App ID** (`ca-app-pub-XXXX~ZZZZ`).
2. Inside **each** app, go to **Ad units → Add ad unit** and create **2 ad units**:
   - **Interstitial** (e.g., `cs_interstitial`)
   - **Rewarded** (e.g., `cs_rewarded`)
3. Paste the **2 App IDs** into `project.godot` under `[admob]`:
   - `general/android/app_id="..."`
   - `general/ios/app_id="..."`
4. Paste the **4 Ad Unit IDs** into `PROD_IDS` inside `scripts/autoload/ad_manager.gd`.

> **Critical Policy Warnings**:
>
> - **App IDs** contain a tilde (`~`); **Ad Unit IDs** contain a slash (`/`). A missing or malformed App ID will crash the app on launch on Android/iOS.
> - **Never click live production ads on your own devices.** Register your personal devices under **AdMob → Settings → Test devices** using their Advertising ID / IDFA.

---

## 4. Privacy Policy, GDPR/UMP, ATT & `app-ads.txt`

1. **`app-ads.txt`**: Host `store/app-ads.txt` at your developer domain root (`https://donutbitestudio.com/app-ads.txt`):
   ```text
   google.com, pub-4353954491556133, DIRECT, f08c47fec0942fa0
   ```
   _(Replace the publisher ID if publishing under a different AdMob account.)_
2. **Privacy Policy Page**: Publish the policy based on `store/privacy_policy_template.md` at `https://donutbitestudio.com/water-cat-dog/policy.html` (or update `[app_info]` in `project.godot`).
3. **AdMob Privacy & Messaging**:
   - In **AdMob → Privacy & messaging**, create and **Publish** a **European regulations (GDPR)** message for both Android and iOS apps.
   - Create and **Publish** an **IDFA explainer (ATT)** message for the iOS app. (`export_presets.cfg` already provides bilingual `NSUserTrackingUsageDescription` and `PrivacyInfo.xcprivacy` data declarations.)

---

## 5. Debugging Mobile Ad Logs

Inspect live Android AdMob / UMP logs via ADB:

```bash
adb logcat -s godot poing-godot-admob
```

Confirm before release:

- Debug `.apk` / Xcode debug build displays **Test Ad** on both Buy Menu Rewarded, Game Over Rewarded, and Game Over Interstitial.
- `FORCE_TEST_IDS == false` and all 4 `PROD_IDS` entries are replaced with real production unit IDs before final store export.
