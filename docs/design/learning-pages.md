# Các trang học: spec thiết kế lại

Phạm vi: Từ vựng (3 màn), Trò chuyện (3 màn), khuôn cho Ngữ pháp, Flashcard, Tiến độ và trạng thái "chưa mở". Home, thanh tab, Uni, route và logic giữ nguyên. Bản nhìn được: `learning-pages-mockup.html` cùng thư mục (thêm `?light` để xem giao diện sáng).

**Bản 2 (2026-12-21), theo ý chủ dự án:** bỏ tiêu đề lớn và dòng phụ ở các trang tab, mỗi màn chỉ giữ thứ dùng để học.

---

## 1. Dấu hiệu slop đang có

| Dấu hiệu | Ở đâu |
|---|---|
| Uni to ở giữa, tiêu đề và phụ đề căn giữa bên dưới, lặp 4 màn | `topics_screen.dart:62`, `scenario_picker_screen.dart:52`, `review_screen.dart:51`, `coming_soon_screen.dart:35` |
| Một thẻ bo 24 viền 1,5 dùng cho mọi thứ: chủ đề, từ, tình huống, lỗi, cách nói | `nav_card.dart`, `SoftCard` trong `review_screen.dart` và `word_card_view.dart` |
| Icon trong vòng tròn tím nhạt ở đầu mỗi dòng, 5 đến 10 lần một màn | `IconBubble` qua `NavCard` |
| Tím trên nền tím: nền, thẻ, viền, nút, icon cùng một sắc. Home có 5 màu sao, vào trong thì mất hết | mọi màn học |
| Chữ không mang tin: "Học từ theo chủ đề" trên danh sách chủ đề, "20 từ" lặp ở mọi dòng | `topics_screen.dart:66,74` |
| Nội dung hay nhất bị cắt bằng "…": câu mở đầu của Uni, định nghĩa của từ | `NavCard.subtitle` (`maxLines: 1`) |
| Sao trang trí bay lung tung, đè lên cả tiêu đề | `DreamySky` qua `PageShell(dreamy: true)` |
| Một hàng cao 60 chỉ để chứa nút đổi sáng/tối | `PageShell` |
| Chi tiết từ: một thẻ nhỏ rồi 60% màn trống | `word_screen.dart` |
| Mic phập phồng mãi dù không có gì xảy ra; mặt Uni lặp ở header và cạnh từng bong bóng | `mic_button.dart:93`, `chat_bubble.dart:45`, `chat_screen.dart:133` |
| Trang chưa mở: nút to nhất là "Về trang chủ", trong khi thanh tab đã có | `coming_soon_screen.dart:47` |

## 2. Hướng thiết kế

- **Product:** app cho người Việt học tiếng Anh: nhặt từ theo chủ đề, nói chuyện với Uni, rồi ôn lại đúng những từ mình đã nhặt.
- **Character:** tò mò, gần gũi, kiên nhẫn.
- **World:** bản đồ sao trên trời đêm của Uni, tiếp nối Home. Trang học là lúc nhìn gần vào bầu trời đó.
- **Moments:** (1) mỗi chủ đề là một chòm sao đúng 20 ngôi, vẽ thành hình của chủ đề; (2) mỗi trang tính năng có một vật mang màu của ngôi sao tương ứng ở Home: bong bóng xanh trời ở Trò chuyện, thẻ bạc hà ở Flashcard, ô trống vàng chanh ở Ngữ pháp, vạch hồng ở Tiến độ.
- **Signature:** **sao vàng = thứ bạn đã giành được.** Một từ đã lưu, một câu trả lời đúng, một ngày có học. Sao vàng không dùng để trang trí ở bất kỳ đâu. Ngoại lệ có chủ ý: ở chat, sao vàng là lượt nói.

Template check: bỏ chữ "Uni" đi thì vẫn còn 20 từ = 20 sao, tín hiệu qua lại giữa Uni và mic, chuỗi ngày là đường nối sao. Không app nào khác dùng lại được nguyên xi.

## 3. Khuôn trang chung

### 3.1 Đầu trang

- **Trang tab: không có đầu trang.** Thanh tab đã nói đang ở đâu, nên nội dung bắt đầu ngay ở y = 20 (Từ vựng: hàng tab mức ở y = 12). Trình đọc màn hình đọc tên trang từ thanh tab.
- **Trang con:** một hàng cao 48, lề ngang 24, cách mép trên 12: `[quay lại 48] [tên, 17/22 đậm] [số liệu 13 textMuted, nếu có]`. Nút quay lại không viền, lùi trái 12 để mũi tên thẳng lề 24. Không có dòng phụ.
- Bỏ `ThemeToggleButton` ở các trang học. Nút này vẫn có ở Home, Hồ sơ và Cài đặt.
- Chữ to nhất mỗi màn là nội dung học: từ đang học và mặt thẻ (34), câu hỏi ngữ pháp (22). Tên mục là nhãn 14 `textMuted`.

### 3.2 Nhịp

- Giữa hai nhóm 24, trong nhóm 12, giữa tiêu đề và dòng phụ 4. Đáy trang 40 (tránh vòng tròn thanh tab nhô 22).
- Các dòng trong danh sách cách nhau bằng khoảng trống, không có vạch ngăn. Vạch 1 px `line` chỉ còn dưới hàng tab mức, dưới đầu trang chat và trên chân trang tổng kết.
- Nút chính ghim đáy, cao 56. Mỗi màn chỉ một nút `primary`.

### 3.3 Khi nào dùng gì

| Kiểu | Dùng khi | Ví dụ |
|---|---|---|
| Hàng trên nền trống | Danh sách để đọc và chọn | 20 từ, 4 tình huống, lỗi, cách nói |
| Hình trên nền trống | Mỗi mục có hình riêng | chủ đề |
| Bong bóng | Chỉ khi là lời ai đó nói | chat, câu ví dụ, giải thích |
| Thẻ đặc màu | Chỉ khi là một tấm thẻ thật | flashcard |
| Ô viền | Chỉ khi là lựa chọn phải bấm | 4 đáp án |

Không còn thẻ bọc nhóm nội dung ở các trang học.

### 3.4 Uni ở đâu và làm gì

Mỗi màn chỉ một Uni, và Uni luôn có việc.

| Màn | Vị trí | Việc |
|---|---|---|
| Chủ đề | Cạnh ngôi sao kế tiếp của chủ đề đang học dở, 42 px | Đánh dấu "đang học tới đây" |
| 20 từ | Cạnh từ chưa lưu đầu tiên trên chòm sao, 56 px | Như trên. Lưu xong một từ thì nhảy sang sao kế |
| Một từ | Trái, cạnh câu ví dụ, 88 px | Đọc câu ví dụ. Vui lên trong lúc đọc |
| Chọn tình huống | Trái dưới, 128 px | Chính là mục "Free talk": mời nói tự do |
| Chat | Trái dưới, đối diện mic, 72 px | Người đối thoại, nét mặt theo pha |
| Tổng kết | Trái trên, cạnh câu nhận xét, 72 px | Báo kết quả |
| Ngữ pháp | Trái, trên nút "Câu tiếp", 72 px, chỉ hiện sau khi trả lời | Giải thích bằng tiếng Việt |
| Kho thẻ | Ngồi trên chồng "Đã nhớ", 88 px | Chồng càng dày, Uni càng cao |
| Phiên ôn | Ló nửa mặt sau mép trên thẻ, 96 px | Phản ứng theo hướng vuốt |
| Tiến độ | Ở ô hôm nay trên lịch, 40 px | Đánh dấu hôm nay |
| Chưa mở | Ngủ trên mép mặt trăng, phải dưới, 124 px, nghiêng 14° | Trang này đang nghỉ |

---

## 4. Component

### 4.1 Mới (4 cái dùng ngay)

**`Constellation`** (`lib/core/widgets/constellation.dart`): `CustomPaint` vẽ điểm và đường nối. Dùng cho chủ đề, 20 từ, một từ, dãy 10 câu, lịch 35 ngày, trang chưa mở. Lý do: một painter thay cho icon chủ đề, thanh tiến độ, biểu đồ và nền sao.

- Painter nhận `points`, `links`, và trạng thái từng điểm: sáng hay mờ. Hình đọc bằng `StarShape.parse(chuỗi)`. Cung 10 câu, lịch 35 ngày và trạng thái `miss` thêm khi làm Ngữ pháp, Tiến độ.
- Tham số widget: `lit` (Set<int>), `here` (int?, vòng chọn), `uniSize` (double?).
- Lưới hình chủ đề 24×16. `u = (rộng − 2·đệm)/23`, cao = `15u + 2·đệm`, đệm 9 (rộng ≤ 200) hoặc 14.

| Thứ vẽ | Rộng ≤ 200 | Lớn hơn |
|---|---|---|
| Sao sáng: `moeStarPath` có sẵn (sao 5 cánh ở Home, không dùng sao 4 cánh vì giống biểu tượng AI), màu `moon` | r 6,5 | r 10,5 |
| Sao mờ: chấm `textMuted` (α 0,6 tối; 0,8 sáng) | r 2 | r 3 |
| Đường mờ `textMuted` α 0,42 | 1,25 | 1,75 |
| Đường sáng, chỉ khi hai đầu cùng sáng: tối `moon` α 0,62, sáng `UniPalette.outline` α 0,7 | 1,25 | 1,75 |
| Vòng `here`: r 12,5, viền 2 `primary`, nền `background`, sao rỗng r 8 bên trong | không dùng | có |

- Giao diện sáng: sao vàng thêm viền 1,1 px `UniPalette.outline` (giống sao ở Home) để đủ tương phản.
- Vị trí Uni: điểm chưa sáng đầu tiên, dời ra xa tâm hình (11,5; 7,5) một đoạn 0,55 × cỡ Uni, kẹp để không lòi khỏi khung quá 8 px. Sáng đủ 20 thì đậu ở điểm cuối, `joy: 1`.
- Kèm `WordStar(lit)` 16 px cho đầu hàng.

**`LearnRow`** (`lib/core/widgets/learn_row.dart`), thay `NavCard`: `leading` (rộng cố định), `title`, `body` (không cắt dòng), `trailing`, `onTap`. Đệm dọc 10 đến 12, cao tối thiểu 56. Không vạch ngăn, không mũi tên, không viền, không nền; hover và nhấn dùng `InkWell` với `surfaceSoft`.

**`UniSays`** (`lib/core/widgets/speech_bubble.dart`, thay `SpeechBubble` cũ không ai dùng): Uni và bong bóng đuôi trái cạnh nhau. Tham số `size`, `joy`, `orbit`, `fill`, `child`, `onTap`, `tooltip`. Dùng ở: một từ, chọn tình huống, tổng kết, ngữ pháp, trạng thái rỗng và lỗi.

**`TurnDock`** (`lib/features/conversation/presentation/widgets/turn_dock.dart`), thay `_MicRow`: xem 6.2.

### 4.2 Sửa

- `Uni`: không truyền `tone` thì lấy màu đã chọn trong Hồ sơ qua `UniScope` (đặt ở gốc app). Trang mới cứ dùng `Uni(...)`, không cần truyền màu.
- `PageShell`: thêm `title`, `trailing` (số liệu bên phải), `footer` (ghim đáy), `maxWidth`. Không truyền `title` thì y như cũ, nên trang đăng nhập và cài đặt không đổi.
- `CuteIcon`: thêm `backColor` để tô riêng lớp sau của icon duotone.
- `CorrectedText`: xem 6.2.
- `WordCardView`: chỉ còn là hàng gọn cho trang tổng kết. Nút lưu tách ra `SaveWordButton`, dùng chung với trang một từ.
- `MicButton`: bỏ nhịp thở và ba vòng sóng (đã có đường tín hiệu), cỡ 72.

### 4.3 Dùng lại nguyên

`AppButton`, `RoundIconButton`, `AppLinkButton`, `SpeakButton`, `ErrorBanner`, `Uni`, `SpacePalette`, `StreakPill`.

### 4.4 Hình 20 chòm sao

Mỗi cặp ký tự là một điểm (x rồi y, cơ số 36). Cách nhau bằng dấu cách, `/` là nhấc bút, `*` là nối về điểm đầu nét. Thứ tự điểm là thứ tự từ trong `vocabulary.json`. Đặt trong `lib/features/vocabulary/presentation/topic_shapes.dart`, kèm test: mỗi hình đúng 20 điểm.

| id | Hình | Chuỗi |
|---|---|---|
| daily_life | mặt trời mọc | `1b 6b 78 a6 e6 h8 ib nb/c1 c3/53 75/j3 h5/27 48/m7 k8/7e he` |
| school | sách mở | `c4 92 52 13 18 1d 5c 9c ce fc jc nd n8 n3 j2 f2*/c7 cb/46 86` |
| food_drinks | tách nóng | `35 a5 h5 h9 fd ad 5d 39*/j6 m7 ma ib/2f af if/73 62 70/c3 d1` |
| hobbies | tay cầm chơi game | `73 a4 e4 h3 k5 m9 md je gb cb 8b 5e 2d 29 45*/68 98/f8 h6 j8` |
| feelings | mặt cười | `c1 g2 i5 j8 ib ge cf 8e 6b 58 65 82*/95 97/f5 f7/8a ac ec ga` |
| family_friends | hai người | `61 83 65 43*/2e 2a 47 87 aa ae/h1 j3 h5 f3*/de da f7 j7 la le` |
| home | ngôi nhà | `c0 h3 m7 j7 jb jf ef ea ca aa af 5f 5b 57 27 73*/b5 d5 d7 b7*` |
| weather_nature | mây mưa | `4a 28 35 64 82 c1 f2 h5 k5 m8 ka ca*/6c 5f/ac 9f/ec df/ic hf` |
| getting_around | xe buýt | `22 82 e2 j2 m6 mb eb 8b 2b 26*/56 i6/5d 6f 8f 9d/fd gf if jd` |
| phone_internet | điện thoại bắt sóng | `31 71 b1 b6 ba bf 7f 3f 3a 36*/6d 8d/e6 f8 ea/h3 j5 k8 jb hd` |
| travel | máy bay | `m8 j7 e7 c5 91 61 97 47 24 04 18 0c 2c 49 99 6f 9f cb e9 j9*` |
| work | cặp táp | `85 82 f2 f5 i5 l5 la lf ff 8f 2f 2a 25 55*/5a aa ac dc da ia` |
| health | tim và nhịp đập | `cf 8c 59 36 33 61 91 c4 f1 i1 l3 l6 j9 gc*/77 a7 ba d6 e8 h8` |
| technology | máy tính | `51 91 e1 i1 i5 ia ea 9a 5a 55*/1e 6e ce he me/84 a6 88/c8 f8` |
| environment | chiếc lá | `39 46 64 92 e1 k1 l5 j9 hb ed 9e 6d*/1f 8a d7 h4/85 a8/g9 f6` |
| education | mũ cử nhân | `c1 h3 m5 h7 c9 77 25 73*/69 6c 9e cf fe ic i9/m7 m9 mb le ne` |
| arts_media | nốt nhạc | `6b 4c 3e 6f 8d 89 85 82 e1 k0 k4 k8 kb id fc ga i9/a5 e4 i3` |
| communication | hai bong bóng | `21 81 e1 e5 e9 89 5c 59 29 25*/h5 k5 n5 n9 nd kd kf hd dd 9d` |
| mind_emotions | bóng đèn | `c0 g1 i4 i7 fa fc 9c 9a 67 64 81*/9e fe/a6 c8 e6/22 43/m2 k3` |
| society | dãy nhà | `1f 19 59 54 82 b4 bb eb e6 j6 ja ma mf*/86 89 8c/g9 gc/3b 3d` |
| (trang) grammar | mảnh ghép | `44 94 91 e1 e4 j4 j7 m7 mb jb jf ef ec 9c 9f 4f 4b 7b 77 47*` |
| (trang) flashcards | hai tấm thẻ | `34 94 f4 f9 ff 9f 3f 39*/68 c8/6b ab/71 b1 g1 k1 k5 k9 kc hc` |
| (trang) progress | mầm cây | `a9 69 36 22 63 95*/d6 e3 h1 m0 l4 i6*/ce cc ca c7/4f 8f/gf kf` |

---

## 5. Từ vựng

### 5.1 Chủ đề

1. Hàng đầu là ba mức, dạng tab chữ có gạch chân 2 px `primary`, cao 48, cách nhau 24, vạch 1 px chạy hết bề ngang. Dùng `TabBar(isScrollable: true)` để có sẵn bàn phím và semantics. `LevelPicker` viên thuốc vẫn dùng trong Hồ sơ.
2. Lưới chòm sao, cách tab 24: hai cột thẳng hàng, khe 16, hàng cách 32. Mỗi ô: `Constellation` rộng hết cột, dưới là tên (`titleMedium`). Chủ đề đã lưu ít nhất một từ mới có thêm "7/20" (`bodySmall`). Không có chú giải: sao sáng và con số nằm cạnh nhau là đủ hiểu.

Thứ tự đọc và focus: trái, phải, trái, phải, theo thứ tự trong file. Đang học dở = chủ đề có số từ đã lưu cao nhất mà chưa đủ 20 trong mức đang xem; chưa lưu từ nào thì là chủ đề đầu.

### 5.2 20 từ của một chủ đề

- Đầu trang: "Travel", bên phải "7/20". Đầu trang ghim, phần dưới cuộn.
- `Constellation` rộng 288, giữa cột, cách đầu trang 12. Sao thứ i là từ thứ i.
- Danh sách `LearnRow`: `WordStar`, từ (`titleMedium`), định nghĩa đầy đủ (14/20). 20 từ nằm liền nhau như trang từ điển.

### 5.3 Một từ

- Đầu trang chỉ có tên chủ đề.
- Chòm sao rộng 300 với `here` = vị trí từ này. Bấm lưu thì sao rỗng đầy lên.
- Từ: Baloo 2 34/40. Token dài nhất không vừa thì giảm cỡ theo tỉ lệ (đo bằng `TextPainter`), không ngắt giữa từ. Dưới là IPA và từ loại (15, `textMuted`). Nút nghe 48 bên phải, không viền.
- Định nghĩa: Nunito 20/28, `textPrimary`.
- `UniSays` 88: câu ví dụ 16/22, từ đang học in đậm, icon loa. Cả bong bóng là nút nghe.
- Nút ghim đáy: "Thêm vào flashcard" / "Add to flashcards" (`primary`). Đã lưu: "Đã thêm" / "Added", kiểu `secondary`, không bấm được.

### 5.4 Trạng thái

| Trạng thái | Hiển thị |
|---|---|
| Đang tải danh sách từ | Hàng tab hiện ngay, dưới để trống (đọc từ asset, dưới 1 khung hình) |
| Đang tải từ đã lưu | Chòm sao toàn sao mờ, chưa hiện số để không báo sai |
| Chưa lưu từ nào | Chòm sao toàn sao mờ, Uni đậu ở sao đầu của chủ đề đầu tiên |
| Lỗi đọc danh sách | `UniSays(sorrow)`: "Có lỗi xảy ra, thử lại nhé" + nút "Thử lại" |
| Lưu lỗi | SnackBar như hiện tại, sao giữ nguyên rỗng |
| Đủ 20/20 | Hình sáng trọn, "20/20", Uni `joy` |
| Không đủ quyền | Hết phiên thì router về `/welcome` như hiện tại |

---

## 6. Trò chuyện

### 6.1 Chọn tình huống

- Không có đầu trang. Trạng thái "chưa nối AI" (`convStatusNoAi`) chỉ hiện trong màn chat.
- 4 tình huống có bối cảnh: `LearnRow`, icon duotone 32 (nét `textPrimary`, lớp sau màu sao Trò chuyện), tên, **trọn câu mở đầu** của Uni. Bấm là vào chat như cũ.
- "Free talk" khác bản chất nên khác hình: Uni 128 (có quỹ đạo) ở trái dưới, tự nói câu mở đầu trong bong bóng xanh trời `#B6D7FF`, chữ `#2B2147`. Vẫn là mục cuối, bấm một lần là vào chat.

### 6.2 Chat

**Đầu trang** cao 64: quay lại, tên tình huống, "Kết thúc". Lượt nói đã thấy ở bệ nói nên không nhắc lại ở đây. Ngoại lệ: bản không có AI thì dưới tên có dòng `convStatusNoAi`. Không còn mặt Uni ở đây.

**Tin nhắn:** bỏ avatar cạnh bong bóng, vì Uni đứng ngay bên dưới. Bong bóng Uni: `surfaceSoft`. Bong bóng người học: xanh trời `#B6D7FF`, chữ `#2B2147` ở cả hai giao diện. Góc dưới phía người nói bo 6. Bỏ dòng giờ.

**Từ sai:** nền `#FFE6EF`, chữ `#B0305C`, gạch sóng (cặp `dangerSoft`/`onDangerSoft` của bản sáng, dùng ở cả hai giao diện vì bong bóng luôn sáng). Bấm vào thì **phần giải thích mở ngay trong bong bóng**, dưới một vạch mờ: cách sửa in đậm, rồi ghi chú tiếng Việt 14/20. Bấm lại hoặc bấm lỗi khác thì đóng. Bấm vào chỗ trống của bong bóng mở lỗi đầu tiên, nên vùng bấm thật luôn ≥ 48. Lý do bỏ tooltip: tự tắt sau 6 giây, che tin bên dưới, khó dùng với trình đọc màn hình.

**`TurnDock`** (cao khoảng 108, đệm 16): `Uni 72 | đường tín hiệu + chữ + "Gõ chữ" | mic 72`. Nhìn vào biết ngay đang tới lượt ai. Chữ trạng thái là 14 `textSecondary` và là vùng đọc trực tiếp; "Gõ chữ" không kèm icon.

| Pha | Uni | Đường tín hiệu | Sao lượt | Mic | Chữ (vi / en) |
|---|---|---|---|---|---|
| `aiSpeaking` | joy 0,6 | sóng `primary`, cao ở phía Uni | trái | mờ, khoá | Chờ Uni nói xong / Wait for Uni |
| `waitingUser` | happy | phẳng | phải | `primary` | Bấm để nói / Tap to speak |
| `waitingUser`, chưa `micReady` | happy | phẳng | phải | mờ | Đang chuẩn bị mic… / Getting the mic ready… |
| `listening` | happy | sóng `danger` theo `level`, cao ở phía mic | phải | `danger`, icon dừng | Bấm để dừng / Tap to stop |
| `transcribing`, `thinking` | sleepy (nhắm mắt) | phẳng | giữa | mờ, khoá | Đang nghĩ… / Thinking… |
| `error` | sorrow 0,6 | phẳng | giữa | `primary`, icon thử lại | Thử lại / Try again |

- Lỗi AI: dải `_Notice` như cũ nằm ngay trên bệ.
- Mic mờ khi đang chuẩn bị chỉ là hình; bấm vẫn như logic hiện tại.
- **Gõ chữ:** `Uni 44 | ô nhập | nút 48`. Nút là mic khi ô trống và mic dùng được, là Gửi khi có chữ. Mic hỏng hẳn (`speechOff`) thì luôn là Gửi, lời báo nằm ở `_Notice`.

### 6.3 Tổng kết

- Đầu trang: "Order a drink".
- `UniSays` 72, câu tính từ dữ liệu: "Đúng 2 trong 3 câu" / "2 of 3 sentences correct". Không câu nào đúng: "Có 2 chỗ cần sửa". Không lỗi: "Không có lỗi nào, giỏi lắm", `joy`.
- **Chỗ cần sửa:** câu gốc 17/26 có tô lỗi, rồi mỗi lỗi một cặp: chữ sai gạch ngang màu `danger`, chữ đúng in đậm `textPrimary`, dòng giải thích tiếng Việt. Không có lỗi thì bỏ cả mục, vì Uni đã nói.
- **Cách nói tự nhiên hơn:** hàng gồm câu đã nói (13, mờ), câu gợi ý (`titleMedium`), nút nghe 48.
- **Từ vựng nên học:** `WordCardView`: từ, IPA, định nghĩa; bên phải là nút nghe và nút "Thêm vào flashcard" (icon `cards`). Đã lưu thì icon thành sao vàng.
- "Xong" / "Done" ghim đáy.
- Đang tải phần AI: ba chấm của `TypingBubble` + "Uni đang viết nhận xét…" ở đúng chỗ nội dung sẽ hiện. Lỗi: `ErrorBanner` + "Thử lại"; phần lỗi ở trên vẫn đọc được.

---

## 7. Khuôn cho trang tương lai

### 7.1 Ngữ pháp

- Không có đầu trang. Đang ở câu mấy thì nhìn cung sao; trình đọc màn hình đọc "Câu 4/10".
- `Constellation.arc(10)` cao 42: đúng là sao vàng, sai là vòng rỗng `danger`, chưa làm là chấm mờ.
- Câu hỏi `titleLarge` (22) dòng 36. Chỗ trống là ô vàng chanh `#FFE9A6`, chữ `#2B2147`, bo 10; trả lời xong thì điền đáp án đúng. Ô rộng bằng đáp án dài nhất để lúc điền không có gì xê dịch.
- 4 đáp án: ô viền 1,5 `line`, cao 56, bo 18, cách nhau 8. Sau khi chọn: đúng có viền 2 `success` + dấu tích, chọn sai có viền 2 `danger` + dấu x, còn lại mờ chữ. Kết quả luôn có icon, không chỉ dựa vào màu.
- Uni chỉ hiện sau khi trả lời (chừa sẵn chỗ để trang không nhảy): đúng thì `joy`, "Đúng rồi"; sai thì đọc `explanation_vi`.
- "Câu tiếp" / "Next" ghim đáy, câu 10 là "Xem kết quả" / "See results".
- Màn bắt đầu: cung sao của lượt trước, "Lần trước 8/10" (lần đầu thì không có dòng này), Uni nói mỗi lượt có gì, nút "Bắt đầu 10 câu". Màn kết quả: cung sao, Uni nói "8/10 câu đúng", các câu sai theo mẫu "Chỗ cần sửa" ở 6.3, nút "Làm lượt mới".

### 7.2 Flashcard

**Kho:** hai chồng thẻ, trái "Chưa nhớ", phải "Đã nhớ", khớp hướng vuốt lúc ôn.

- Chồng trái 152×224 bạc hà `#B2E8D1`, mặt trên là từ sẽ ôn đầu tiên. Chồng phải 144×132 nền `surface`, Uni ngồi trên. Số lớp dưới mỗi chồng: `ceil(n/5)`, từ 0 đến 5, mỗi lớp lệch 4 px và nghiêng 1,4°. Chồng phải cao thêm 8 px mỗi 5 thẻ, tối đa 172.
- Mặt thẻ chỉ có từ. Dưới mỗi chồng một dòng: số (22) và nhãn. Không có danh sách "Thêm gần đây".
- Đáy: "Ôn 14 từ chưa nhớ" (nút chính), "Ôn cả 23 từ" (nút chữ).
- Rỗng: `UniSays`: "Chưa có thẻ nào. Lưu từ ở phần Từ vựng hoặc sau mỗi buổi nói." + nút "Mở Từ vựng".

**Phiên ôn:** đầu trang là nút quay lại, vạch 4 px và "6/14" trên cùng một hàng. Thẻ đặc bạc hà cao tối đa 480, bo 24, lộ mép thẻ sau 14 px. Mặt trước: từ 34, IPA, nút nghe 56, "Chạm để xem nghĩa" / "Tap to see the meaning". Mặt sau: định nghĩa 20/28, câu ví dụ, nút nghe. Hai nút đáy "Chưa nhớ" (trái) và "Đã nhớ" (phải) làm đúng việc của vuốt. Kéo thẻ sang phải thì Uni `joy` tăng dần, sang trái thì `sorrow` tối đa 0,3. Nút không có mũi tên; chữ dài thì thu nhỏ, hai nút không xếp chồng.

**Cuối phiên:** Uni nói "Nhớ 8 trong 13 từ", danh sách từ chưa nhớ kèm nghĩa và nút nghe, nút "Ôn lại 5 từ chưa nhớ", nút chữ "Xong".

### 7.3 Tiến độ

- Một hàng: "5 ngày liên tiếp" (17 đậm) bên trái, "Hôm nay 6/10" (13) bên phải. Dưới là vạch 8 px màu sao Tiến độ.
- Lịch 35 ngày, 7 cột, ô cuối là hôm nay (Uni 40 đứng đó). Nghỉ: chấm mờ. Có học: sao r 6. Đạt mục tiêu: sao r 10. Ngày học liền nhau được nối; chuỗi hiện tại dùng đường sáng. Sang hàng mới thì đường chạy tới mép rồi vào từ mép kia. Đây là biểu đồ chính duy nhất. Chú giải chỉ có "Có học" và "Đạt mục tiêu".
- "Từ đã lưu": 3 hàng theo mức, vạch 6 px và số `13/200`. Từ lấy từ buổi nói không thuộc mức nào nên không tính ở đây.
- Mất mạng: thông báo lỗi và nút "Thử lại" ở đầu trang; phần nào đã tải được vẫn hiện, không hiện số 0 giả. Hôm nay chưa học thì chuỗi tới hôm qua vẫn sáng, Uni đứng riêng.
- Dựng ở `progress_screen.dart`, lịch là `StarDays` trong `constellation.dart`.

### 7.4 Chưa mở (`ComingSoonScreen`)

> Đã xoá khỏi code ngày 2026-12-21, khi trang cuối cùng (Tiến độ) dựng xong. Giữ mô tả lại để tham khảo.

- Trang tab không có đầu trang.
- `Constellation` hình của trang đó, toàn sao mờ.
- "Uni đang chuẩn bị bài này" (17 đậm) và một câu nói rõ trang sẽ có gì:
  - Tiến độ: "Lịch học 5 tuần và số từ bạn đã lưu." / "Your last five weeks and the words you saved."
- Không có nút "Về trang chủ": thanh tab và nút quay lại đã làm việc đó.
- Mép mặt trăng vẽ bằng công thức `_horizonMoon` của `space_backdrop.dart` (tách thành hàm dùng chung).

### 7.5 Dữ liệu

| Cần | Có chưa |
|---|---|
| Đã lưu x/20, tổng từ đã lưu, từ theo mức | Có: `savedWordKeysProvider` giao với `vocabularyProvider` |
| Streak, hôm nay/mục tiêu, trình độ | Có |
| Lịch 35 ngày | Có: `activitySummaryProvider`, trường `lastDays` |
| Danh sách thẻ, `status`, ghi kết quả ôn | Có: `savedWordsProvider`, `reviewWordProvider` |
| Câu hỏi, điểm lần trước | Có: `grammarQuestionsProvider`, `recentRoundsProvider` |

Không có màn nào dùng lịch sử buổi nói.

---

## 8. Sáng và tối, tương phản

Chỉ đổi token, không đổi bố cục. Màu mang chữ (xanh trời, bạc hà, vàng chanh) giống nhau ở hai giao diện vì chữ trên đó luôn là `#2B2147`. Vạch mảnh dùng `SpacePalette.stars` (đậm ở bản sáng, nhạt ở bản tối).

| Cặp | Tỉ lệ | Cần |
|---|---|---|
| `#2B2147` trên xanh trời / bạc hà / vàng chanh | 10,0 / 10,9 / 12,4 | 4,5 |
| `#B0305C` trên `#FFE6EF` | 5,2 | 4,5 |
| `textMuted` trên nền: tối / sáng | 6,3 / 4,6 | 4,5 |
| Sao vàng trên nền tối / viền sao trên nền sáng | 14 / 9,1 | 3 |
| Sao mờ trên nền: tối / sáng | 3,1 / 3,1 | 3 |

Trạng thái đã lưu khác nhau cả hình (sao và chấm) lẫn cỡ, không chỉ khác màu.

## 9. Cỡ màn

- **320 px:** chủ đề giữ 2 cột khi `(rộng − 16)/2 ≥ 116 × textScale`, không thì 1 cột, chòm sao 128 bên trái, chữ bên phải. Bệ nói: Uni 56, mic 64. Hai nút phiên ôn xếp dọc nếu chữ không vừa.
- **Chữ 1,3 lần:** không khoá chiều cao hàng nào, chữ xuống dòng, trang cuộn. Nút ghim đáy giữ nguyên. Màn thấp dưới 640: chòm sao ở màn một từ co còn 180 rộng, bỏ khoảng trống co giãn.
- **Web rộng:** trang chủ đề `maxWidth` 720, 3 cột từ 640 trở lên. Các trang còn lại giữ 480 vì là một luồng đọc hoặc một việc duy nhất; nới ra chỉ làm dòng chữ dài khó đọc.

## 10. Bàn phím và trình đọc màn hình

- Thứ tự: quay lại, tab mức, nội dung, nút đáy, thanh tab. Vòng focus 2 px `primary`, bo theo hình (lưới chòm sao: bo 18 quanh cả ô).
- Chủ đề đọc: "Travel, 7/20 từ đã lưu, nút". Hình và Uni không có node riêng.
- Hàng từ đọc: "Đã thêm, itinerary, A plan of the places…". Tiêu đề trang và tên mục có `header: true`.
- Chat: chữ trạng thái ở bệ nói là `liveRegion`. Từ sai là nút: "a orange, có lỗi, bấm để xem cách sửa"; mở ra thì đọc phần giải thích. Đường tín hiệu và sao lượt bị loại khỏi semantics.
- Ngữ pháp: phím 1 đến 4 chọn đáp án, Enter sang câu. Kết quả đọc qua `liveRegion`.
- Flashcard: Space lật, mũi tên trái/phải chấm. Mặt sau chỉ có trong semantics khi đã lật.
- Lịch: một node tóm tắt "Có học 17 trong 35 ngày, đạt mục tiêu 8 ngày", không phải 35 node. Chuỗi ngày đã được đọc ở tiêu đề ngay trên.

## 11. Chuyển động

| Khi | Hiệu ứng | Thời lượng |
|---|---|---|
| Lưu một từ | Sao từ rỗng sang đầy, co giãn 0,6 → 1, hai đường kề sáng dần | 280 ms `easeOutCubic` |
| Quay lại trang 20 từ | Uni trượt sang sao kế | 280 ms |
| Đổi lượt trong chat | Sao lượt trượt giữa Uni, giữa đường và mic | 280 ms |
| Đang nói / đang nghe | Sóng chạy, chỉ khi có tiếng thật | theo pha |
| Uni đọc câu ví dụ | `joy` 0 → 0,6 tới khi `speak()` xong | 160 ms |
| Mở giải thích lỗi | `AnimatedSize` | 160 ms |
| Lật thẻ / thẻ bay ra | Xoay quanh trục dọc / trượt và mờ | 280 ms |

Không có hiệu ứng lặp nào khác. `MotionScope` tắt: mọi thứ đổi ngay, sóng thành đường phẳng, thẻ đổi mặt không xoay.

## 12. Token và chữ

**Đổi 1 màu:** `AppColors.light.success` `#2E8F72` → `#1C7559`. Lý do: màu này đang làm chữ sửa lỗi trong chat và tổng kết, tỉ lệ chỉ 3,4 đến 3,9 nên trượt AA; màu mới là 4,8 trở lên.

**Thêm 1 getter:** `LearningFeature.tone` trả `UniTone` (từ vựng oải hương, flashcard bạc hà, ngữ pháp chanh vàng, trò chuyện trời xanh, tiến độ hồng đào). Đây là thứ tự màu `SpacePalette.stars` đang ghi cứng ở Home.

**Cỡ chữ ngoài thang:** Nunito 20/28 cho định nghĩa (`bodyLarge.copyWith`), Baloo 2 34/40 cho từ đang học và mặt thẻ (`displaySmall.copyWith`).

**Chữ mới (vi / en):**

| Key | vi | en |
|---|---|---|
| `wordsSaved` (chỉ cho trình đọc màn hình) | {saved}/{total} từ đã lưu | {saved} of {total} words saved |
| `reviewSummary` | Đúng {ok} trong {total} câu | {ok} of {total} sentences correct |
| `reviewFixes` | Có {fixes} chỗ cần sửa | {fixes} things to fix |
| `reviewUnchecked` (kết thúc khi Uni chưa trả lời câu cuối) | Uni chưa kịp chấm câu cuối | Uni didn't get to check the last sentence |
| `convMistake` (chỉ cho trình đọc màn hình) | {word}: có lỗi, bấm để xem cách sửa | {word}: mistake, tap to see the fix |
| 3 câu ở 7.4 | | |

Sửa: `reviewNoMistakes` bỏ dấu chấm than. Không còn dùng: `convPickTitle`, `convPickSubtitle`, `comingSoonBody`, `comingSoonTitle`, `soonProgress`, `reviewTitle`, `reviewTurns`.

## 13. Xoá được

- `lib/core/widgets/nav_card.dart`.
- Trong `topics_screen.dart`: bảng icon của chủ đề (hình chòm sao thay thế).
- Trong `chat_screen.dart`: `_MicRow`, Uni ở đầu trang, `_opened` và dòng giờ. Trong `chat_bubble.dart`: avatar.
- Trong `mic_button.dart`: `AnimationController`, `_ring`, `StreamBuilder` (chuyển sang đường tín hiệu).
- Trong `corrected_text.dart`: `Tooltip` và `GlobalKey<TooltipState>`.
- Trong `review_screen.dart`: `_MistakeCard`, `_PhraseCard`, `_spaced`.
- `dreamy` và `SkyCenter` ở 3 trang học. `DreamySky`, `IconBubble`, `SoftCard`, `ChoiceGroup` giữ lại vì đăng nhập, Hồ sơ và Cài đặt còn dùng.

`test/learn_flow_test.dart` đang tìm `NavCard`, chuỗi "→" và câu "giỏi lắm!", phải sửa theo.

## 14. Đã dựng theo phương án đề xuất

1. **Trang chủ đề:** lưới 2 cột (**đề xuất**: thấy được cả 5 chủ đề, hình là nhân vật chính) hay danh sách 1 cột, chòm sao nhỏ bên trái (quét tên nhanh hơn, nhưng gần với bản cũ).
2. **Giải thích lỗi trong chat:** mở ngay trong bong bóng (**đề xuất**) hay giữ khung nổi tự tắt như hiện tại.
