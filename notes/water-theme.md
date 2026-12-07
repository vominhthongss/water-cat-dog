# Phương án: Water Cat Dog (đổi chủ đề sang súng nước)

Trạng thái: ĐÃ LÀM XONG (code, model, map, icon, bản web).

## 1. Tên game
- Đổi thành **Water Cat Dog** (`project.godot`, màn hình tiêu đề, `store/`).

## 2. Vũ khí
- Súng thật → súng nước làm sẵn (không có tự chế).
- Mỗi phe một bộ skin riêng, chỉ số giữ nguyên. Tên hai phe xài chung.
- Giữ nguyên `id` vũ khí để không vỡ logic, save, shop.

| Hiện tại | Tên mới |
|---|---|
| AK-47 | Súng Xịt |
| M4A1-S | Súng Xịt Êm (có giảm thanh) |
| AWP | Súng Nước Tỉa |
| P90 | Súng Nước Liên Thanh |
| Nova | Súng Vòi Sen |
| Desert Eagle | Súng Nước Nhỏ |
| USP-S | Súng Nước Lục Êm (có giảm thanh) |
| Karambit | (đã bỏ — không còn cận chiến) |
| HE Grenade | Bong Bóng Nước |
| Flashbang | Bong Bóng Choáng |
| (mới) | Bong Bóng Khói |
| C4 | Bình Tưới Khổng Lồ |

Quy tắc: tên mới do Thông đặt, phải hỏi Thông trước.

## 3. Hiệu ứng và âm thanh
- Bỏ chớp lửa nòng → tia nước. Tracer → dòng nước xanh.
- Trúng người: tóe nước. Máu giữ như cũ (không có "độ ướt").
- Bình tưới nổ: cột nước phun lên.
- Tiếng súng → tiếng xịt nước.

## 4. Bong bóng khói (món mới)
- Đám bọt che tầm nhìn vài giây.
- Bot không nhìn xuyên qua được.
- Thêm vào shop mua đồ.

## 5. Map (giữ nguyên bố cục, chỉ thay vỏ và đồ vật)
| Map cũ | Chế độ | Map mới | Đồ vật |
|---|---|---|---|
| Dust Sector | Đặt bom | Sân Sau Nhà | hàng rào gỗ, thùng các-tông, bao thức ăn, chậu cây, chuồng chó, cổng giàn hoa |
| Cargo Dock | Đặt bom | Công Viên Nước | cầu trượt, hồ phao, phao tròn, ghế nằm, cổng phun nước |
| Old Citadel | Đặt bom | Nhà Bếp | tủ lạnh, quầy bếp, hộp ngũ cốc, nồi lớn, ghế đẩu |
| Snow Outpost | Đấu đội | Phòng Chủ | giường, tủ áo, hộp giày, gối, chồng sách |
| Killhouse | Đấu đội | Phòng Tắm | bồn tắm, máy giặt, thùng đồ giặt |
| Night Refinery | Đấu đội | Gara Ban Đêm | xe hơi, thùng đồ nghề, can nước, kệ sắt |

Cảm giác chung: chó mèo "tí hon" chạy giữa đồ vật lớn.

## 6. Model 3D
- Dựng bằng code (low-poly) trong `ProceduralModels.gd`.
- Viết tool xuất ra `.glb` (giống `tools/export_bot_models.gd`): `assets/models/props/`, `assets/models/weapons/`.
- Xuất lại bot để cầm súng nước.
- Container chưa có Godot: tải Godot đúng bản về để chạy, hoặc Thông chạy tool trên máy.

## Ghi chú khi làm
- Tên tiếng Anh là bản tui đề xuất (Water Rifle, Bone, Long Dried Fish, Smoke Bubble...), Thông đổi được trong `Localization.gd`.
- Bong Bóng Khói: phím Q (ném) / phím 6 (chọn), nút KHÓI trên cảm ứng, mua tối đa 1 quả, giá $300.
- Icon: `tools/render_store_icons.gd` chụp model Súng Nước Trường thật trong game (cần màn hình hoặc xvfb).
- GLB: `tools/export_water_models.gd` xuất súng, bong bóng, bình tưới, đồ vật map ra `assets/models/weapons|props` (có `.gdignore`, không vào bản build).

## File liên quan
- `scripts/core/GameTypes.gd`, `scripts/core/Localization.gd`, `scripts/core/MapData.gd`
- `scripts/models/ProceduralModels.gd`, `scripts/ui/WeaponIcons.gd`
- `scripts/game/FpsGameController.gd`, `scripts/audio/TacticalAudio.gd`
- `scripts/world/ArenaBuilder.gd`, `scripts/world/ProceduralTextures.gd`
- `tools/export_bot_models.gd`, `assets/models/`
- `project.godot`, `store/`
