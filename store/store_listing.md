# Nội dung trang Store — Water Cat Dog

## Bộ ảnh chuẩn Store

| Dùng cho                            | File                                                                   | Kích thước                    |
| ----------------------------------- | ---------------------------------------------------------------------- | ----------------------------- |
| Google Play: icon ứng dụng          | `store/play_store_icon_512.png`                                        | 512×512, PNG không trong suốt |
| Google Play: ảnh nổi bật (bắt buộc) | `store/feature_graphic_1024x500.png`                                   | 1024×500, PNG 24-bit          |
| App Store: icon                     | Lấy từ bản build (`assets/icons/ios_appstore_1024.png`), không tải lên | 1024×1024, RGB8 không alpha   |
| Android Adaptive Icons              | `assets/icons/adaptive_*_432.png` + `icon_192.png`                     | 432×432 / 192×192             |

Tạo lại toàn bộ bộ icon (chụp model 3D Súng Xịt, cần màn hình để render 3D):

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --script tools/render_store_icons.gd
```

---

## Tiếng Việt

**Tên (≤ 30 ký tự, dùng thống nhất cho tất cả ngôn ngữ):** Water Cat Dog

**Mô tả ngắn (≤ 80 ký tự):**
Chó đại chiến mèo bằng súng nước 3D! Đấu bot, bong bóng nước, chơi offline.

**Mô tả đầy đủ:**
Phe Chó và phe Mèo đại chiến bằng súng nước trong **Water Cat Dog**!

• 7 khẩu súng nước: Súng Xịt, Súng Xịt Êm, Tỉa, Liên Thanh, Vòi Sen, Súng Nước Nhỏ, Lục Êm. Mỗi phe có bộ màu súng riêng
• Bong Bóng Nước, Bong Bóng Choáng và Bong Bóng Khói (giữ để ném xa)
• Chế độ Bình Tưới Khổng Lồ: phe mèo đặt bình tưới, phe chó phải khóa lại kịp giờ
• 3 chế độ gồm Đấu Đội, Bình Tưới và Bắn Chủ
• 7 bản đồ: Sân Sau Nhà, Công Viên Nước, Nhà Bếp, Phòng Chủ, Phòng Tắm, Gara Ban Đêm, Nhà Chủ
• Bot 3 cấp độ biết đi tuần, bọc sườn, ẩn nấp và bị choáng khi dính bong bóng
• Hỗ trợ 9 ngôn ngữ: Tiếng Việt, English, 日本語, 繁體中文, 简体中文, 한국어, ไทย, Français, Deutsch, chuyển đổi tức thì

**Từ khóa (Google Play):** súng nước, chó mèo, bắn súng, đấu bot, offline, 3d, water gun, cat, dog

**App Store, phụ đề (≤ 30 ký tự):** Chó mèo đại chiến súng nước

**App Store, từ khóa (≤ 100 ký tự):** water gun,cat,dog,shooter,offline,bot,3d,splash,bubble,arena,fun

---

## English

**Name (≤ 30 chars, unified across all languages):** Water Cat Dog

**Short description (≤ 80 chars):**
Dogs vs cats water gun battle in 3D! Smart bots, water balloons, play offline.

**Full description:**
Team Dog and Team Cat face off with water guns in **Water Cat Dog**!

• 7 water guns: Water Rifle, Silent Water Rifle, Water Sniper, Water Sprayer, Water Shotgun, Big Water Pistol, Silent Water Pistol, each team with its own color skin
• Water Balloons, Stun Bubbles and Smoke Bubbles (hold to throw farther)
• Giant Watering Can mode: cats place it, dogs must shut it off in time
• 3 modes including Team Battle, Watering Can and Shoot the Owner
• 7 maps: Backyard, Water Park, Kitchen, Owner's Bedroom, Bathroom, Night Garage, Owner's House
• Smart bots across 3 tiers that patrol, flank, take cover and get stunned by bubbles
• Available in 9 languages: English, Vietnamese, Japanese, Traditional Chinese, Simplified Chinese, Korean, Thai, French, German

**Keywords (Google Play):** water gun, cats vs dogs, shooter, bot match, offline, 3d, splash

**App Store subtitle (≤ 30 chars):** Dogs vs Cats Water Gun Battle

**App Store keywords (≤ 100 chars):** water gun,cat,dog,shooter,offline,bot,3d,splash,bubble,arena,fun

---

## Đối tượng & độ tuổi (13+)

Game nhắm tới **thiếu niên và người lớn (13+)**, không có tạo tài khoản, không chat, không mua hàng.

**Quy tắc viết nội dung store:** mô tả, ảnh chụp, video không dùng các từ như "cho bé", "trẻ em", "bé yêu",
"thiếu nhi", "kids", "for children", "toddler", và không nhắc tới tuổi mẫu giáo/tiểu học. Nội dung hiện tại ở
trên đã đạt quy tắc này.

### Google Play Console → App content → Target audience and content

| Câu hỏi                                                      | Trả lời                                                                                                               |
| ------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------- |
| Target age groups                                            | Chỉ tick **13–15**, **16–17**, **18 and over**. KHÔNG tick nhóm dưới 13.                                              |
| Could your store listing unintentionally appeal to children? | **No**                                                                                                                |
| Ads                                                          | Yes, contains ads                                                                                                     |
| Content rating (IARC)                                        | Trả lời thật: bạo lực hoạt hình (súng nước, không máu), không ngôn từ xấu, không đánh bạc, không tương tác người dùng |

Nếu Google hỏi lại vì thấy hình chó mèo hoạt hình, trả lời (Policy status → Appeal / phản hồi email):

> Water Cat Dog is designed for teens and adults (13+). It is a tactical team shooter with water guns,
> computer-controlled bots that flank and take cover, 7 weapon types, throwable water balloons and objective-based
> modes. The store listing makes no reference to children, the target audience in Play Console
> excludes every age group under 13, the app has no accounts or chat, and the ad content rating is
> capped at T (Teen). The cartoon animal theme is a stylistic choice for a competitive shooter, not
> an indication that the app is intended for children.

### App Store Connect → Age Rating

Trả lời bảng câu hỏi mới (2026) đúng thực tế: Cartoon or Fantasy Violence = **Infrequent/Mild**
(hoặc Frequent/Intense nếu thấy bắn súng là liên tục), còn lại **None**; không có User-Generated Content,
không chat, không Shared Location, không Dating. Nếu kết quả tự tính thấp hơn 13+, dùng **Age Rating Override**
nâng lên **13+** để khớp Google Play. Không chọn "Made for Kids".

---

## Thông tin liên hệ / URL (Google Play & App Store)

| Mục                     | Giá trị                                                 |
| ----------------------- | ------------------------------------------------------- |
| Developer               | `donutbitestudio`                                       |
| Package / Bundle ID     | `com.donutbitestudio.watercatdog`                       |
| Website / Marketing URL | `https://donutbitestudio.com`                           |
| Support URL             | `https://donutbitestudio.com/water-cat-dog/`            |
| Privacy Policy URL      | `https://donutbitestudio.com/water-cat-dog/policy.html` |
| app-ads.txt URL         | `https://donutbitestudio.com/app-ads.txt`               |
