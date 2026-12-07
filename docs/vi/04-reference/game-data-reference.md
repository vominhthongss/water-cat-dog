# Tài liệu Tra cứu Dữ liệu Game — CS Cat Dog

> **Phương pháp**: Diátaxis (Tài liệu tra cứu kỹ thuật)  
> **Nguồn chân lý**: `scripts/core/GameTypes.gd`, `scripts/core/GameRules.gd`, `scripts/core/MapData.gd`, `scripts/game/FpsGameController.gd`  
> **Ngôn ngữ**: [English](../../en/04-reference/game-data-reference.md) | Tiếng Việt

---

## 1. Bảng Thông số 10 Vũ khí (`GameTypes.WEAPONS`)

| ID | Tên | Loại | Ô | Giá | Thưởng hạ | Sát thương | HS | Xuyên giáp | Xuyên tường | RPM | Tự động | Băng / Dự trữ | Nạp (s) | Rút (s) | Hệ số chạy | Spread gốc | Spread chạy | Tầm (m) | Đặc trưng |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `ak47` | AK-47 | Rifle | 1 | \$2,700 | \$300 | 36 | 3.9× | 77.5% | 60% | 600 | Có | 30 / 90 | 2.4 | 0.78 | 0.88 | 0.0040 | 0.0110 | 120 | Giật hình số 7 (12 bước) |
| `m4a1s` | M4A1-S | Rifle | 1 | \$2,900 | \$300 | 33 | 3.2× | 70.0% | 50% | 600 | Có | 20 / 80 | 2.2 | 0.72 | 0.90 | 0.0025 | 0.0085 | 120 | Giảm thanh · đạn chụm (9 bước) |
| `awp` | AWP | Sniper | 1 | \$4,750 | \$100 | 115 | 4.0× | 97.5% | 82% | 41 | Không | 5 / 30 | 3.2 | 0.92 | 0.80 | 0.0006 | 0.0250 | 180 | Ống ngắm · kéo chốt & tự ngắm lại |
| `p90` | P90 | SMG | 1 | \$2,350 | \$300 | 25 | 3.0× | 69.0% | 35% | 857 | Có | 50 / 100 | 2.6 | 0.62 | 0.96 | 0.0110 | 0.0045 | 85 | Tiểu liên 50 viên cơ động cao |
| `nova` | Nova | Shotgun | 1 | \$1,050 | \$900 | 22 × 8 | 2.2× | 50.0% | 20% | 68 | Không | 8 / 32 | 2.2 | 0.74 | 0.91 | 0.0480 | 0.0050 | 42 | 8 viên đạn ghém · thưởng hạ cao |
| `deagle` | Desert Eagle | Pistol | 2 | \$700 | \$300 | 58 | 3.8× | 93.0% | 65% | 240 | Không | 7 / 35 | 2.0 | 0.56 | 0.95 | 0.0030 | 0.0120 | 100 | Súng lục .50 AE · 1 viên trúng đầu |
| `usps` | USP-S | Pistol | 2 | \$200 | \$300 | 32 | 3.8× | 50.5% | 25% | 350 | Không | 12 / 24 | 1.9 | 0.48 | 0.98 | 0.0025 | 0.0060 | 90 | Súng phụ giảm thanh mặc định |
| `karambit` | Karambit | Melee | 3 | \$0 | \$1,500 | 55 | 1.5× | 85.0% | 0% | 120 | Không | ∞ | — | 0.42 | 1.15 | 0.0000 | 0.0000 | 2.6 | +15% tốc chạy · không gây tiếng ồn |
| `he_grenade` | Lựu Đạn Nổ | Grenade | 4 | \$300 | \$300 | 98 | 1.0× | 65.0% | 0% | 60 | Không | 1 (tối đa 2) | — | 0.45 | 1.00 | 0.0000 | 0.0000 | 8.5 | Sát thương vùng · nổ sau 1.45s–2.05s |
| `flashbang` | Lựu Đạn Choáng | Grenade | 5 | \$200 | \$0 | 0 | 1.0× | 0.0% | 0% | 60 | Không | 1 (tối đa 2) | — | 0.45 | 1.00 | 0.0000 | 0.0000 | 16.0 | Làm mù chiến thuật · nổ sau 1.20s–1.75s |

> **Vật phẩm mua được (`BUYABLE_WEAPON_IDS` + Giáp)**: `ak47`, `m4a1s`, `awp`, `p90`, `nova`, `deagle`, `he_grenade`, `flashbang` và `kevlar_helmet` (`$1,000` mới / `$350` sửa khi `armor > 0`).

---

## 2. Công thức Đạn đạo, Độ tản đạn & Vật lý (`GameRules`)

### 2.1 Tính sát thương (`calculate_ballistic_damage`)
1. **Hệ số vùng trúng**:
   - `HEAD`: `damage * headshot_multiplier`
   - `CHEST`: `damage * 1.0`
   - `LIMB`: `damage * 0.75`
2. **Suy giảm theo cự ly** (từ trên `8.0m`, chặn đáy ở `0.25×`):
   - `dist_factor = max(0.25, 1.0 - max(0.0, distance - 8.0) * falloff_rate)`
   - `falloff_rate`: Sniper `0.001` · Rifle/Pistol/Khác `0.0035` · SMG `0.011` · Shotgun `0.032`
3. **Xuyên vật cản**: Nhân liên tiếp với `wall_penetration` cho mỗi vật cản xuyên được (`crate`, `sandbag`, `barrel`).
4. **Giáp & Mũ bảo hộ**:
   - Có tác dụng khi `target_armor > 0` VÀ (`target_has_helmet` nếu trúng `HEAD`, HOẶC trúng `CHEST`). Tay/chân (`LIMB`) không được giáp giảm.
   - `hp_damage = max(1, round(base * armor_penetration))`
   - `armor_damage = min(target_armor, max(1, round((base - hp_damage) * 0.55)))`

### 2.2 Độ tản đạn động (`compute_dynamic_spread`)
- Cơ sở: `spec.base_spread`
- Súng có ống ngắm (`awp`):
  - Chưa bật ống ngắm: `+0.042`
  - Đã bật ống ngắm, đứng trên mặt đất và `horizontal_speed < 0.35 m/s`: trả về trực tiếp `base_spread * (0.65 nếu ngồi, 1.0 nếu đứng)`.
- Di chuyển: `+ horizontal_speed * spec.move_spread_factor`
- Trên không (`not is_grounded`): `+ 0.055`
- Ngồi: `× 0.72`
- Độ nở tâm do giật: `+ recoil_bloom * 0.015`

### 2.3 Hằng số Di chuyển & Chiến đấu (`FpsGameController`)

| Hằng số / Tham số | Giá trị | Ghi chú |
| --- | --- | --- |
| Tốc độ chạy đứng | `6.4 m/s` | Nhân với `move_speed_multiplier` của súng (`×0.55` khi mở ống ngắm) |
| Tốc độ đi nhẹ (`Shift` / Joycon `< 55%`) | `3.8 m/s` | Không phát tiếng bước chân và không bị Bot nghe |
| Tốc độ ngồi | `3.2 m/s` | Chiều cao collider `1.3m` (đứng `1.8m`); tầm mắt `1.12m` (đứng `1.62m`) |
| Vận tốc nhảy / Trọng lực | `5.6 m/s` / `17.5 m/s²` | Ma sát đất `11.5`, gia tốc đất `48.0`, gia tốc không trung `12.0` |
| Bán kính nghe tiếng bước chân | `12.0 m` | Phát mỗi `2.2m` quãng đường chạy |
| Thời gian gồng lựu đạn | `0.90 s` | Vận tốc `14.5 → 31.5 m/s`, nâng `3.2 → 6.2 m/s`, cộng `35%` vận tốc người chơi |
| Bán kính nhặt đổi súng | `2.6 m` | Ưu tiên khẩu gần hướng nhìn của camera nhất |
| Thời gian đóng băng đầu hiệp | `3.0 s` | Cho phép xoay camera; khóa di chuyển, bắn, lựu đạn và Bot |
| Cửa sổ chuỗi Multi-Kill | `6.0 s` | Hết hạn sẽ reset chuỗi về `0` |
| Số hiệp / Quân số tối đa | `5` hiệp / `10v10` | Tối đa 19 Bot (9 đồng minh + 10 địch) |
| Bom C4: Đặt / Gỡ / Nổ / Bán kính | `3.0 s` / `4.0 s` / `35.0 s` / `2.8 m` | Chỉ áp dụng trên bản đồ `BOMB` |

---

## 3. Tra cứu Kinh tế

| Sự kiện | Biến động Tiền | Quy tắc / Trần |
| --- | --- | --- |
| Khởi đầu trận | `$3,500` | `+ $1,500` nếu đã nhận thưởng QC trận sau (trần `$16,000`) |
| Thắng hiệp | `+$3,250` | Trần `$16,000` |
| Thua hiệp | `+$1,900` | Trần `$16,000` |
| Hạ địch | `+$100` đến `+$1,500` | Theo cột `kill_reward` từng vũ khí |
| Quảng cáo Rewarded (Kho Vũ Khí / Trận sau) | `+$1,500` | Tự nguyện trên Mobile / giả lập ở Debug |
| Giáp Kevlar + Mũ (mua mới) | `-$1,000` | Cấp `100` giáp + mũ |
| Giáp Kevlar + Mũ (sửa / bổ sung mũ) | `-$350` | Khi `0 < giáp < 100` hoặc chưa có mũ |

---

## 4. Tra cứu bot (`GameRules` & `GameTypes`)

### 4.1 Thông số theo Độ khó (`get_difficulty_tuning`)

| Tham số | `RECRUIT` (Tân binh) | `TACTICAL` (Chiến thuật) | `ELITE` (Tinh nhuệ) |
| --- | --- | --- | --- |
| Độ trễ phản xạ | `0.58 s` | `0.34 s` | `0.19 s` |
| Sai số ngắm (`rad`) | `0.085` | `0.045` | `0.022` |
| Độ dài loạt bắn | `3` | `4` | `5` |
| Tần suất lách ngang | `0.7` | `1.4` | `2.1` |
| Tốc độ di chuyển | `3.9 m/s` | `4.5 m/s` | `5.0 m/s` |
| Máu tối đa | `90` | `100` | `110` |
| Tỉ lệ bắn đầu | `8%` | `18%` | `34%` |
| Ngưỡng máu nấp | `20%` | `28%` | `35%` |
| Thời gian nhớ âm thanh | `2.5 s` | `4.2 s` | `6.0 s` |

### 4.2 Vai trò (Archetype) & Thứ tự ưu tiên trạng thái (`evaluate_bot_next_state`)
- **Vai trò**: `ENTRY` (đẩy mạnh/bọc sườn, không rút lui khi thấp máu), `ANCHOR` (giữ vị trí, rút nấp khi thấp máu), `SNIPER` (cầm `AWP`, chủ động đổi vị trí/bọc sườn nếu đối thủ áp sát dưới `9.0m`).
- **Thứ tự ưu tiên chuyển trạng thái**: `KO` → `BLINDED` → `RELOAD` → `TAKE_COVER` → `FLANK` (Sniper cự ly gần) / `ENGAGE` → `FLANK` (Entry nghe địch xa) / `INVESTIGATE` → `PATROL`.

---

## 5. Danh mục 6 Bản đồ (`MapData`)

Mỗi bản đồ cung cấp đủ **10 điểm spawn CT** (phía Nam `+Z`, nhìn về Bắc `yaw = 0`) và **10 điểm spawn T** (phía Bắc `-Z`, nhìn về Nam `yaw = PI`).

| Map ID | Tên hiển thị (VI / EN) | Chế độ | Nửa kích thước (m) | Khu Đặt Bom | Chủ đề / Điểm nhấn |
| --- | --- | --- | --- | --- | --- |
| `dust_sector` | Khu Sa Mạc / Dust Sector | `BOMB` | `34.0` (`68×68m`) | A `(-20, 0, -10)` · B `(22, 1.2, -4)` | Sa thạch sa mạc · `watchtower` |
| `cargo_dock` | Cảng Container / Cargo Dock | `BOMB` | `34.0` (`68×68m`) | A `(-20.5, 0, -7.5)` · B `(21, 1.1, 2)` | Bến cảng hoàng hôn · `harbor_crane` |
| `old_citadel` | Thành Cổ / Old Citadel | `BOMB` | `34.0` (`68×68m`) | A `(-20, 0, -9)` · B `(20, 0, -9)` | Sân đá vôi sáng · `citadel_dome` |
| `snow_outpost` | Tiền Đồn Tuyết / Snow Outpost | `TEAM_BATTLE` | `34.0` (`68×68m`) | Không | Căn cứ băng tuyết · `radar_tower` |
| `killhouse` | Nhà Kho CQB / Killhouse Warehouse | `TEAM_BATTLE` | `28.0` (`56×56m`) | Không | Nhà kho cận chiến gọn · `warehouse_truss` |
| `night_refinery` | Lọc Dầu Đêm / Night Refinery | `TEAM_BATTLE` | `34.0` (`68×68m`) | Không | Nhà máy lọc dầu đêm · `refinery_stack` |

### Phân loại Vật liệu Xuyên tường
- **Xuyên đạn (`penetrable: true`)**: `crate` (`wood`), `sandbag` (`sandbag`), thùng phuy nhỏ `barrel` (`metal`).
- **Chặn đạn (`penetrable: false`)**: `wall`, `arch`, `ramp_block` (`concrete`), `container` (`metal`), bồn chứa lớn ở nhà máy lọc dầu và tường biên `cliff`.
