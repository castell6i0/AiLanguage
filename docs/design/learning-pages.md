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
- **Moments:** (1) mỗi chủ đề là một ngôi sao có icon của chủ đề, vàng dâng từ đáy lên theo số từ đã lưu (trước 2026-12-23 là chòm sao 20 ngôi vẽ tay); (2) mỗi trang tính năng có một vật mang màu của ngôi sao tương ứng ở Home: nút mic xanh ở Trò chuyện, thẻ bạc hà ở Flashcard, ô trống vàng chanh ở Ngữ pháp, vạch hồng ở Tiến độ.
- **Signature:** **sao vàng = thứ bạn đã giành được.** Một từ đã lưu, một câu trả lời đúng, một ngày có học. Sao vàng không dùng để trang trí ở bất kỳ đâu. Riêng ngôi sao chủ đề có nền vàng nhạt ngay từ đầu (người dùng chọn ngày 2026-12-23); phần vàng đậm dâng lên mới là thứ đã giành được. (Ở chat từng có sao vàng chỉ lượt nói, đã bỏ ngày 2026-12-22.)

Template check: bỏ chữ "Uni" đi thì vẫn còn 20 từ = 20 sao, chuỗi ngày là đường nối sao. Không app nào khác dùng lại được nguyên xi.

## 3. Khuôn trang chung

### 3.1 Đầu trang

- **Trang tab: không có đầu trang.** Thanh tab đã nói đang ở đâu, nên nội dung bắt đầu ngay ở y = 20 (Từ vựng: hàng tab mức ở y = 12). Trình đọc màn hình đọc tên trang từ thanh tab.
- **Trang con:** một hàng cao 48, lề ngang 24, cách mép trên 12: `[quay lại 48] [tên, 17/22 đậm] [số liệu 13 textMuted, nếu có]`. Nút quay lại không viền, lùi trái 12 để mũi tên thẳng lề 24. Không có dòng phụ.
- Bỏ `ThemeToggleButton` ở các trang học. Nút này vẫn có ở Home, Hồ sơ và Cài đặt.
- Chữ to nhất mỗi màn là nội dung học: từ đang học và mặt thẻ (34), câu hỏi ngữ pháp (22). Tên mục là nhãn 14 `textMuted`.

### 3.2 Nhịp

- Giữa hai nhóm 24, trong nhóm 12, giữa tiêu đề và dòng phụ 4. Đáy trang 40 (tránh vòng tròn thanh tab nhô 22).
- Các dòng trong danh sách cách nhau bằng khoảng trống, không có vạch ngăn. Vạch 1 px `line` chỉ còn dưới hàng tab mức và trên chân trang tổng kết.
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

Mỗi màn chỉ một Uni, và Uni luôn có việc. Riêng chat có một Uni cạnh mỗi lượt nói của Uni và một Uni đứng yên ở đầu trang.

**Nền Uni mờ** (từ 2026-12-26, `UniBackdrop` trong `lib/core/widgets/uni_backdrop.dart`): sau mọi trang học (Từ vựng, Trò chuyện, tổng kết, Ngữ pháp, Flashcard, Tiến độ) có một Uni đang cười, đường kính 55% chiều cao màn hình (không rộng hơn màn hình), làm mờ và chỉ đậm 32% (sáng) hoặc 20% (tối) để chữ vẫn đọc được. Uni xoay tít quanh trục đứng như con mèo trong meme OIIA: 4 vòng trong 2,6 giây, nhanh dần rồi chậm dần, sau đó dừng 2,4 giây nhìn người học và lặp lại. Lúc nhanh nhất vẫn dưới 3 vòng mỗi giây để không thành nhấp nháy. Tắt "Hiệu ứng ngôi sao" trong Cài đặt thì Uni đứng yên. Uni này không tính vào "một Uni mỗi màn", trình đọc màn hình bỏ qua. Mỗi khung hình vẽ và làm mờ ở cỡ 136 px rồi mới phóng to, nên nhẹ máy. Bật bằng `PageShell(uniBehind: true)`. Vì nền này, `textMuted` đổi `#776D96` → `#665C87` (sáng) và `#9F96C0` → `#B5ACD4` (tối).

| Màn | Vị trí | Việc |
|---|---|---|
| Một từ | Trái, cạnh câu ví dụ, 88 px | Đọc câu ví dụ. Vui lên trong lúc đọc |
| Chat | Trái, cạnh bong bóng đầu của mỗi lượt Uni nói, 36 px | Người đang nói. Chỉ Uni ở tin mới nhất cử động, nét mặt theo pha |
| Tổng kết | Trái trên, cạnh câu nhận xét, 72 px | Báo kết quả |
| Ngữ pháp | Trái, trên nút "Câu tiếp", 72 px, chỉ hiện sau khi trả lời | Giải thích bằng tiếng Việt |
| Kho thẻ | Ngồi trên chồng "Đã nhớ", 88 px | Chồng càng dày, Uni càng cao |
| Phiên ôn | Ló nửa mặt sau mép trên thẻ, 96 px | Phản ứng theo hướng vuốt |
| Tiến độ | Ở ô hôm nay trên lịch, 40 px | Đánh dấu hôm nay |
| Chưa mở | Ngủ trên mép mặt trăng, phải dưới, 124 px, nghiêng 14° | Trang này đang nghỉ |

---

## 4. Component

### 4.1 Mới (4 cái dùng ngay)

**`TopicStar`** (`lib/features/vocabulary/presentation/widgets/topic_star.dart`, từ 2026-12-23): ngôi sao `IconStar` của Home, nền vàng nhạt `#FFF0BF`, icon chủ đề ở giữa, phần vàng đậm `UniPalette.stars.first` (`#FFCF4D`) dâng từ đáy lên theo `đã lưu / tổng` (chạy `Motion.medium` khi đổi). Tham số: `topicId`, `saved`, `total`, `radius`. Không có Uni đứng cạnh (bỏ ngày 2026-12-23, vướng mắt). Bảng `topicIcons` (id → icon Phosphor) nằm cùng file: thêm chủ đề mới chỉ cần thêm một dòng, thiếu thì hiện cuốn sách mở.

| Trang | Bán kính |
|---|---|
| Lưới chủ đề | `min(rộng cột × 0,3; 52)` |
| 20 từ | 64 |
| Một từ | 56 |

**`constellation.dart`** còn `StarArc` (dãy 10 câu ngữ pháp), `StarDays` (lịch học ở Tiến độ) và `WordStar(lit)` 16 px cho đầu hàng từ. Sao vàng: `moeStarPath`, màu `moon`; giao diện sáng thêm viền 1,1 px `UniPalette.outline` để đủ tương phản.

**`LearnRow`** (`lib/core/widgets/learn_row.dart`), thay `NavCard`: `leading` (rộng cố định), `title`, `body` (không cắt dòng), `trailing`, `onTap`. Đệm dọc 10 đến 12, cao tối thiểu 56. Không vạch ngăn, không mũi tên, không viền, không nền; hover và nhấn dùng `InkWell` với `surfaceSoft`.

**`UniSays`** (`lib/core/widgets/speech_bubble.dart`, thay `SpeechBubble` cũ không ai dùng): Uni và bong bóng đuôi trái cạnh nhau. Tham số `size`, `joy`, `child`, `onTap`, `tooltip`. Dùng ở: một từ, chọn tình huống, tổng kết, ngữ pháp, trạng thái rỗng và lỗi.

**`TurnDock`** (`lib/features/conversation/presentation/widgets/turn_dock.dart`), thay `_MicRow`: xem 6.2.

### 4.2 Sửa

- `Uni`: không truyền `tone` thì lấy màu đã chọn trong Hồ sơ qua `UniScope` (đặt ở gốc app). Trang mới cứ dùng `Uni(...)`, không cần truyền màu.
- `PageShell`: thêm `title`, `trailing` (số liệu bên phải), `footer` (ghim đáy), `maxWidth`. Không truyền `title` thì y như cũ, nên trang đăng nhập và cài đặt không đổi.
- `CuteIcon`: thêm `backColor` để tô riêng lớp sau của icon duotone.
- `CorrectedText`: xem 6.2.
- `WordCardView`: chỉ còn là hàng gọn cho trang tổng kết. Nút lưu tách ra `SaveWordButton`, dùng chung với trang một từ.
- `MicButton`: bỏ nhịp thở và ba vòng sóng, cỡ 72. Lúc nghe có một vòng đỏ nở theo độ to của giọng.

### 4.3 Dùng lại nguyên

`AppButton`, `RoundIconButton`, `AppLinkButton`, `SpeakButton`, `ErrorBanner`, `Uni`, `SpacePalette`, `StreakPill`.

### 4.4 Icon 20 chủ đề

Trong `topicIcons`: mặt trời mọc, học sinh, bát ăn, tay cầm game, mặt cười, ba người, ngôi nhà, mây và nắng, xe buýt, điện thoại, máy bay, cặp công sở, nhịp tim, laptop, lá cây, mũ tốt nghiệp, bảng màu, bong bóng chat, bộ não, toà nhà. Test `vocabulary_asset_test` bắt mọi chủ đề trong `vocabulary.json` phải có icon. 20 hình chòm sao vẽ tay (`topic_shapes.dart`) đã xoá ngày 2026-12-23.

## 5. Từ vựng

### 5.1 Chủ đề

1. Hàng đầu là ba mức, dạng tab chữ có gạch chân 2 px `primary`, cao 48, cách nhau 24, vạch 1 px chạy hết bề ngang. Dùng `TabBar(isScrollable: true)` để có sẵn bàn phím và semantics. `LevelPicker` viên thuốc vẫn dùng trong Hồ sơ.
2. Lưới ngôi sao, cách tab 24: hai cột (ba cột khi rộng), hàng cách 24. Mỗi ô: `TopicStar` ở giữa, dưới là tên căn giữa (`titleMedium`). Chủ đề đã lưu ít nhất một từ mới có thêm "7/20" (`bodySmall`). Không có chú giải: phần vàng và con số nằm cạnh nhau là đủ hiểu.

Thứ tự đọc và focus: trái, phải, trái, phải, theo thứ tự trong file. Đang học dở = chủ đề có số từ đã lưu cao nhất mà chưa đủ 20 trong mức đang xem; chưa lưu từ nào thì là chủ đề đầu.

### 5.2 20 từ của một chủ đề

- Đầu trang: "Travel", bên phải "7/20". Đầu trang ghim, phần dưới cuộn.
- `TopicStar` bán kính 64, giữa cột, cách trên dưới 16.
- Danh sách `LearnRow`: `WordStar`, từ (`titleMedium`), định nghĩa đầy đủ (14/20). 20 từ nằm liền nhau như trang từ điển.

### 5.3 Một từ

- Đầu trang chỉ có tên chủ đề.
- `TopicStar` bán kính 56. Bấm lưu thì phần vàng dâng thêm một nấc.
- Từ: Baloo 2 34/40. Token dài nhất không vừa thì giảm cỡ theo tỉ lệ (đo bằng `TextPainter`), không ngắt giữa từ. Dưới là IPA và từ loại (15, `textMuted`). Nút nghe 48 bên phải, không viền.
- Định nghĩa: Nunito 20/28, `textPrimary`.
- `UniSays` 88: câu ví dụ 16/22, từ đang học in đậm, icon loa. Cả bong bóng là nút nghe.
- Nút ghim đáy: "Thêm vào flashcard" / "Add to flashcards" (`primary`). Đã lưu: "Đã thêm" / "Added", kiểu `secondary`, không bấm được.

### 5.4 Trạng thái

| Trạng thái | Hiển thị |
|---|---|
| Đang tải danh sách từ | Hàng tab hiện ngay, dưới để trống (đọc từ asset, dưới 1 khung hình) |
| Đang tải từ đã lưu | Sao chưa có vàng, chưa hiện số để không báo sai |
| Chưa lưu từ nào | Sao chưa có vàng |
| Lỗi đọc danh sách | `UniSays(sorrow)`: "Có lỗi xảy ra, thử lại nhé" + nút "Thử lại" |
| Lưu lỗi | SnackBar như hiện tại, sao giữ nguyên rỗng |
| Đủ 20/20 | Hình sáng trọn, "20/20", Uni `joy` |
| Không đủ quyền | Hết phiên thì router về `/welcome` như hiện tại |

---

## 6. Trò chuyện

### 6.1 Mở chat

Từ 2026-12-23 không còn màn chọn tình huống, chỉ còn Free talk. Bấm tab Trò chuyện hoặc ngôi sao Trò chuyện ở Home thì mở thẳng chat toàn màn hình (`/talk`, nằm ngoài các tab). Quay lại hoặc kết thúc sớm thì về đúng chỗ vừa đứng, xem tổng kết xong cũng vậy. Link cũ `/learn/conversation` chuyển sang `/talk`.

### 6.2 Chat

**Đầu trang** (từ 2026-12-26, theo mẫu người dùng gửi) cao 64: nút X, Uni 36 đứng yên có chấm trạng thái, "Uni" và "Online" bên dưới, nút (i) mở bảng 3 dòng cách dùng. Bản không có AI thì chấm xám và hiện `convStatusNoAi` thay cho "Online". "Online" chỉ nghĩa là app có nối AI, mất mạng thì `_Notice` báo.

**Tin nhắn:** người nói đứng ngang đầu bong bóng đầu tiên của lượt, 36 px: Uni bên trái, người học bên phải (ảnh hồ sơ, chưa có ảnh thì chữ cái đầu của tên trên nền `primary`, để chỉ Uni trông giống Uni). Bong bóng bo 22, góc trên phía người nói bo 4. Uni: nền `surface`, viền 1,5 px chuyển `#A855E8` → `#5E6BF0`. Người học: nền `primarySoft`. Chữ `textPrimary` 16/24, đệm 16/12. Bỏ dòng giờ.

**Từ sai:** cặp `dangerSoft`/`onDangerSoft` theo giao diện, gạch sóng. Bấm vào thì **phần giải thích mở ngay trong bong bóng**, dưới một vạch mờ: cách sửa in đậm, rồi ghi chú tiếng Việt 14/20. Bấm lại hoặc bấm lỗi khác thì đóng. Bấm vào chỗ trống của bong bóng mở lỗi đầu tiên, nên vùng bấm thật luôn ≥ 48. Lý do bỏ tooltip: tự tắt sau 6 giây, che tin bên dưới, khó dùng với trình đọc màn hình.

**`TurnDock`**: hàng bàn phím 48, mic 72, X 48, cách nhau 32, chữ trạng thái ở dưới. Chữ trạng thái là 14 `textSecondary` và là vùng đọc trực tiếp. Cả hai nút X (đầu trang và cạnh mic) đều là "Kết thúc": đã nói ít nhất một câu thì mở tổng kết, chưa nói gì thì thoát. Nút Back của Android thoát luôn, không tổng kết.

| Pha | Uni ở tin mới nhất | Mic | Chữ (vi / en) |
|---|---|---|---|
| `aiSpeaking` | joy 0,6 | mờ, khoá | Chờ Uni nói xong / Wait for Uni |
| `waitingUser` | happy | chuyển sắc `#1D8FE8` → `#4F63F0`, icon trắng | Bấm để nói / Tap to speak |
| `waitingUser`, chưa `micReady` | happy | mờ | Đang chuẩn bị mic… / Getting the mic ready… |
| `listening` | happy | `danger`, icon dừng, vòng đỏ nở theo `level` (tới 12 px) | Bấm để dừng / Tap to stop |
| `transcribing`, `thinking` | sleepy (nhắm mắt), cạnh ba chấm | mờ, khoá | Đang nghĩ… / Thinking… |
| `error` | sorrow 0,6 | như `waitingUser`, icon thử lại | Thử lại / Try again |

- Lỗi AI: dải `_Notice` như cũ nằm ngay trên mic.
- Mic mờ khi đang chuẩn bị chỉ là hình; bấm vẫn như logic hiện tại.
- **Gõ chữ:** `ô nhập | nút 48`. Nút là mic khi ô trống và mic dùng được, là Gửi khi có chữ. Mic hỏng hẳn (`speechOff`) thì luôn là Gửi, lời báo nằm ở `_Notice`.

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
- `StarArc` cao 42: đúng là sao vàng, sai là vòng rỗng `danger`, chưa làm là chấm mờ. Vừa trả lời đúng thì sao mới phóng gấp đôi, xoay một vòng rồi thu vào chỗ, đường nối sáng lên khi sao đã vào chỗ (900 ms; tắt hiệu ứng thì hiện ngay).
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
| `textMuted` trên nền: tối / sáng | 8,5 / 5,8 | 4,5 |
| `textMuted` trên nền Uni mờ, chỗ xấu nhất (mắt, miệng): tối / sáng | 4,7 / 3,4 (95% diện tích ≥ 4,5) | 4,5 |
| Sao vàng trên nền tối / viền sao trên nền sáng | 14 / 9,1 | 3 |
| Sao mờ trên nền: tối / sáng | 3,1 / 3,1 | 3 |

Trạng thái đã lưu khác nhau cả hình (sao và chấm) lẫn cỡ, không chỉ khác màu.

## 9. Cỡ màn

- **320 px:** chủ đề giữ 2 cột khi `(rộng − 16)/2 ≥ 116 × textScale`, không thì 1 cột. Hai nút phiên ôn xếp dọc nếu chữ không vừa.
- **Chữ 1,3 lần:** không khoá chiều cao hàng nào, chữ xuống dòng, trang cuộn. Nút ghim đáy giữ nguyên. Màn thấp dưới 640: bỏ khoảng trống co giãn ở màn một từ.
- **Web rộng:** trang chủ đề `maxWidth` 720, 3 cột từ 640 trở lên. Các trang còn lại giữ 480 vì là một luồng đọc hoặc một việc duy nhất; nới ra chỉ làm dòng chữ dài khó đọc.

## 10. Bàn phím và trình đọc màn hình

- Thứ tự: quay lại, tab mức, nội dung, nút đáy, thanh tab. Vòng focus 2 px `primary`, bo theo hình (lưới chủ đề: bo theo ô).
- Chủ đề đọc: "Travel, 7/20 từ đã lưu, nút". Hình và Uni không có node riêng.
- Hàng từ đọc: "Đã thêm, itinerary, A plan of the places…". Tiêu đề trang và tên mục có `header: true`.
- Chat: chữ trạng thái ở bệ nói là `liveRegion`. Từ sai là nút: "a orange, có lỗi, bấm để xem cách sửa"; mở ra thì đọc phần giải thích.
- Ngữ pháp: phím 1 đến 4 chọn đáp án, Enter sang câu. Kết quả đọc qua `liveRegion`.
- Flashcard: Space lật, mũi tên trái/phải chấm. Mặt sau chỉ có trong semantics khi đã lật.
- Lịch: một node tóm tắt "Có học 17 trong 35 ngày, đạt mục tiêu 8 ngày", không phải 35 node. Chuỗi ngày đã được đọc ở tiêu đề ngay trên.

## 11. Chuyển động

| Khi | Hiệu ứng | Thời lượng |
|---|---|---|
| Lưu một từ | Sao từ rỗng sang đầy, co giãn 0,6 → 1, hai đường kề sáng dần | 280 ms `easeOutCubic` |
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
- Bảng icon của chủ đề: `topicIcons` trong `topic_star.dart`.
- Trong `chat_screen.dart`: `_MicRow`, Uni ở đầu trang, `_opened` và dòng giờ. Trong `chat_bubble.dart`: avatar.
- Trong `mic_button.dart`: `AnimationController`, `_ring`, `StreamBuilder` (chuyển sang đường tín hiệu).
- Trong `corrected_text.dart`: `Tooltip` và `GlobalKey<TooltipState>`.
- Trong `review_screen.dart`: `_MistakeCard`, `_PhraseCard`, `_spaced`.
- `dreamy` và `SkyCenter` ở 3 trang học. `DreamySky`, `IconBubble`, `SoftCard`, `ChoiceGroup` giữ lại vì đăng nhập, Hồ sơ và Cài đặt còn dùng.

`test/learn_flow_test.dart` đang tìm `NavCard`, chuỗi "→" và câu "giỏi lắm!", phải sửa theo.

## 14. Đã dựng theo phương án đề xuất

1. **Trang chủ đề:** lưới 2 cột (**đề xuất**: thấy được cả 5 chủ đề, hình là nhân vật chính) hay danh sách 1 cột, chòm sao nhỏ bên trái (quét tên nhanh hơn, nhưng gần với bản cũ).
2. **Giải thích lỗi trong chat:** mở ngay trong bong bóng (**đề xuất**) hay giữ khung nổi tự tắt như hiện tại.
