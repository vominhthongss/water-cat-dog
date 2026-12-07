# Game Data Reference — CS Cat Dog

> **Framework**: Diátaxis (Technical Reference)  
> **Source of Truth**: `scripts/core/GameTypes.gd`, `scripts/core/GameRules.gd`, `scripts/core/MapData.gd`, `scripts/game/FpsGameController.gd`  
> **Language**: English | [Tiếng Việt](../../vi/04-reference/game-data-reference.md)

---

## 1. Weapon Arsenal Specifications (`GameTypes.WEAPONS`)

All 10 weapons across 5 slots:

| ID | Name | Category | Slot | Price | Kill Reward | Base DMG | HS Mult | Armor Pen | Wall Pen | RPM | Auto | Mag / Reserve | Reload (s) | Equip (s) | Move Mult | Base Spread | Move Spread | Range (m) | Special |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `ak47` | AK-47 | Rifle | 1 | \$2,700 | \$300 | 36 | 3.9× | 77.5% | 60% | 600 | Yes | 30 / 90 | 2.4 | 0.78 | 0.88 | 0.0040 | 0.0110 | 120 | 12-step heavy 7-pattern recoil |
| `m4a1s` | M4A1-S | Rifle | 1 | \$2,900 | \$300 | 33 | 3.2× | 70.0% | 50% | 600 | Yes | 20 / 80 | 2.2 | 0.72 | 0.90 | 0.0025 | 0.0085 | 120 | Silenced · tight 9-step spray |
| `awp` | AWP | Sniper | 1 | \$4,750 | \$100 | 115 | 4.0× | 97.5% | 82% | 41 | No | 5 / 30 | 3.2 | 0.92 | 0.80 | 0.0006 | 0.0250 | 180 | Optic scope · bolt cycle + auto-rescope |
| `p90` | P90 | SMG | 1 | \$2,350 | \$300 | 25 | 3.0× | 69.0% | 35% | 857 | Yes | 50 / 100 | 2.6 | 0.62 | 0.96 | 0.0110 | 0.0045 | 85 | High mobility rush SMG |
| `nova` | Nova | Shotgun | 1 | \$1,050 | \$900 | 22 × 8 | 2.2× | 50.0% | 20% | 68 | No | 8 / 32 | 2.2 | 0.74 | 0.91 | 0.0480 | 0.0050 | 42 | 8 pellets per shot · high kill bonus |
| `deagle` | Desert Eagle | Pistol | 2 | \$700 | \$300 | 58 | 3.8× | 93.0% | 65% | 240 | No | 7 / 35 | 2.0 | 0.56 | 0.95 | 0.0030 | 0.0120 | 100 | .50 AE 1-tap headshot |
| `usps` | USP-S | Pistol | 2 | \$200 | \$300 | 32 | 3.8× | 50.5% | 25% | 350 | No | 12 / 24 | 1.9 | 0.48 | 0.98 | 0.0025 | 0.0060 | 90 | Default silenced sidearm |
| `karambit` | Karambit | Melee | 3 | \$0 | \$1,500 | 55 | 1.5× | 85.0% | 0% | 120 | No | ∞ | — | 0.42 | 1.15 | 0.0000 | 0.0000 | 2.6 | +15% sprint speed · silenced |
| `he_grenade` | HE Grenade | Grenade | 4 | \$300 | \$300 | 98 | 1.0× | 65.0% | 0% | 60 | No | 1 (max 2) | — | 0.45 | 1.00 | 0.0000 | 0.0000 | 8.5 | Radial blast · fuse 1.45s–2.05s |
| `flashbang` | Flashbang | Grenade | 5 | \$200 | \$0 | 0 | 1.0× | 0.0% | 0% | 60 | No | 1 (max 2) | — | 0.45 | 1.00 | 0.0000 | 0.0000 | 16.0 | Tactical blind · fuse 1.20s–1.75s |

> **Buyable Items (`BUYABLE_WEAPON_IDS` + Armor)**: `ak47`, `m4a1s`, `awp`, `p90`, `nova`, `deagle`, `he_grenade`, `flashbang`, plus `kevlar_helmet` (`$1,000` new / `$350` repair when `armor > 0`).

---

## 2. Ballistics, Spread & Kinematics Formulas (`GameRules`)

### 2.1 Damage Calculation (`calculate_ballistic_damage`)
1. **Hit Region Multiplier**:
   - `HEAD`: `damage * headshot_multiplier`
   - `CHEST`: `damage * 1.0`
   - `LIMB`: `damage * 0.75`
2. **Distance Falloff** (beyond `8.0m`, floored at `0.25×`):
   - `dist_factor = max(0.25, 1.0 - max(0.0, distance - 8.0) * falloff_rate)`
   - `falloff_rate`: Sniper `0.001` · Rifle/Pistol/Other `0.0035` · SMG `0.011` · Shotgun `0.032`
3. **Wall Penetration**: Multiplied by `wall_penetration` for each penetrated cover collider (`crate`, `sandbag`, `barrel`).
4. **Armor & Helmet Protection**:
   - Protected if `target_armor > 0` AND (`target_has_helmet` on `HEAD`, OR `region == CHEST`). Limbs bypass armor.
   - `hp_damage = max(1, round(base * armor_penetration))`
   - `armor_damage = min(target_armor, max(1, round((base - hp_damage) * 0.55)))`

### 2.2 Dynamic Spread (`compute_dynamic_spread`)
- Base: `spec.base_spread`
- Scope weapon (`awp`):
  - If unscoped: `+0.042`
  - If scoped, grounded, and `horizontal_speed < 0.35 m/s`: returns `base_spread * (0.65 if crouching else 1.0)` directly.
- Movement: `+ horizontal_speed * spec.move_spread_factor`
- Airborne (`not is_grounded`): `+ 0.055`
- Crouching: `× 0.72`
- Recoil bloom: `+ recoil_bloom * 0.015`

### 2.3 Player Movement & Combat Constants (`FpsGameController`)

| Constant / Parameter | Value | Notes |
| --- | --- | --- |
| Standing Run Speed | `6.4 m/s` | Multiplied by weapon `move_speed_multiplier` (`×0.55` when scoped) |
| Silent Walk Speed (`Shift` / soft touch `< 55%`) | `3.8 m/s` | Suppresses footstep audio and enemy hearing detection |
| Crouch Speed | `3.2 m/s` | Player collider height `1.3m` (standing `1.8m`); eye height `1.12m` (standing `1.62m`) |
| Jump Velocity / Gravity | `5.6 m/s` / `17.5 m/s²` | Ground friction `11.5`, ground accel `48.0`, air accel `12.0` |
| Footstep Hearing Radius | `12.0 m` | Emitted every `2.2m` traveled while running |
| Grenade Charge Time | `0.90 s` | Speed `14.5 → 31.5 m/s`, Up Boost `3.2 → 6.2 m/s`, `+35%` player velocity |
| Pickup Interaction Radius | `2.6 m` | Prioritizes dropped weapon closest to camera forward direction |
| Round Freeze Time | `3.0 s` | Look enabled; movement, firing, grenades, and bots frozen |
| Multi-Kill Streak Window | `6.0 s` | Resets streak counter to `0` after expiry |
| Match Length / Max Team Size | `5` rounds / `10v10` | Up to 19 active bots (9 allies + 10 enemies) |
| C4 Plant / Defuse / Fuse / Radius | `3.0 s` / `4.0 s` / `35.0 s` / `2.8 m` | Active on `BOMB` maps only |

---

## 3. Economy Reference

| Event | Cash Change | Cap / Rule |
| --- | --- | --- |
| Match Start | `$3,500` | `+ $1,500` if next-match Rewarded Ad claimed (max `$16,000`) |
| Round Win | `+$3,250` | Capped at `$16,000` |
| Round Loss | `+$1,900` | Capped at `$16,000` |
| Enemy Elimination | `+$100` to `+$1,500` | Per weapon `kill_reward` table |
| Rewarded Ad (Buy Menu / Next Match) | `+$1,500` | Opt-in on mobile / debug simulation |
| Kevlar + Helmet (fresh) | `-$1,000` | Grants `100` armor + helmet |
| Kevlar + Helmet (repair/helmet) | `-$350` | Available when `0 < armor < 100` or missing helmet |

---

## 4. Bot Reference (`GameRules` & `GameTypes`)

### 4.1 Difficulty Tuning (`get_difficulty_tuning`)

| Parameter | `RECRUIT` | `TACTICAL` | `ELITE` |
| --- | --- | --- | --- |
| Reaction Delay | `0.58 s` | `0.34 s` | `0.19 s` |
| Aim Error (`rad`) | `0.085` | `0.045` | `0.022` |
| Burst Length | `3` | `4` | `5` |
| Strafe Frequency | `0.7` | `1.4` | `2.1` |
| Move Speed | `3.9 m/s` | `4.5 m/s` | `5.0 m/s` |
| Bot Max HP | `90` | `100` | `110` |
| Headshot Chance | `8%` | `18%` | `34%` |
| Low-HP Cover Threshold | `20%` | `28%` | `35%` |
| Sound Memory Window | `2.5 s` | `4.2 s` | `6.0 s` |

### 4.2 Archetypes & State Priority (`evaluate_bot_next_state`)
- **Archetypes**: `ENTRY` (pushes/flanks aggressively; ignores low-HP retreat), `ANCHOR` (holds cover, retreats when wounded), `SNIPER` (carries `AWP`, flanks/repositions to cover if target closes within `9.0m`).
- **State Evaluation Priority**: `KO` → `BLINDED` → `RELOAD` → `TAKE_COVER` → `FLANK` (close-range Sniper) / `ENGAGE` → `FLANK` (distant Entry on sound) / `INVESTIGATE` → `PATROL`.

---

## 5. Maps Registry (`MapData`)

Every map provides **10 CT spawns** (South `+Z`, facing North `yaw = 0`) and **10 T spawns** (North `-Z`, facing South `yaw = PI`).

| Map ID | Display Name (EN / VI) | Mode | Half Size (m) | Bomb Sites | Theme / Landmark |
| --- | --- | --- | --- | --- | --- |
| `dust_sector` | Dust Sector / Khu Sa Mạc | `BOMB` | `34.0` (`68×68m`) | A `(-20, 0, -10)` · B `(22, 1.2, -4)` | Desert sandstone · `watchtower` |
| `cargo_dock` | Cargo Dock / Cảng Container | `BOMB` | `34.0` (`68×68m`) | A `(-20.5, 0, -7.5)` · B `(21, 1.1, 2)` | Sunset harbor concrete · `harbor_crane` |
| `old_citadel` | Old Citadel / Thành Cổ | `BOMB` | `34.0` (`68×68m`) | A `(-20, 0, -9)` · B `(20, 0, -9)` | Bright limestone courtyard · `citadel_dome` |
| `snow_outpost` | Snow Outpost / Tiền Đồn Tuyết | `TEAM_BATTLE` | `34.0` (`68×68m`) | None | Arctic research base · `radar_tower` |
| `killhouse` | Killhouse Warehouse / Nhà Kho CQB | `TEAM_BATTLE` | `28.0` (`56×56m`) | None | Compact CQB warehouse · `warehouse_truss` |
| `night_refinery` | Night Refinery / Lọc Dầu Đêm | `TEAM_BATTLE` | `34.0` (`68×68m`) | None | Nocturnal industrial silos · `refinery_stack` |

### Cover Material Penetration Classification
- **Penetrable (`penetrable: true`)**: `crate` (`wood`), `sandbag` (`sandbag`), small `barrel` (`metal`).
- **Impenetrable (`penetrable: false`)**: `wall`, `arch`, `ramp_block` (`concrete`), `container` (`metal`), large refinery silos, and perimeter `cliff` bounds.
