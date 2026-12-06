# Home "Vũ trụ của Uni": spec thiết kế

Bản này thay màn Home "thư viện". Dev code theo đúng số liệu ở đây; chỗ nào ghi "đề xuất" là chỗ người dùng còn chọn được (mục 12).

Nguyên tắc áp dụng (`D:\AI-OS\thiet-ke\nguyen-tac-ui.md`):
- Chỉ dùng `AppColors`, các tông `UniPalette`, `Space`, `Radii`, `Motion` đang có. Không thêm hệ token mới.
- Không glow, không `MaskFilter.blur`, không đổ bóng màu, không chữ gradient, không emoji làm nhãn.
- Nét viền `UniPalette.outline` chỉ dùng cho thứ bấm được (sao) và Uni. Cảnh nền không có viền nên lùi ra sau.

---

## 1. Luồng người dùng

| Luồng | Người dùng làm gì | Kết quả | TC |
|---|---|---|---|
| L1 | Mở Home | Uni lơ lửng ở giữa, 5 sao quay chậm quanh Uni, viên streak ở hàng trên | TC-01, 02, 03, 13, 17 |
| L2 | Rê chuột, chạm giữ hoặc focus vào một sao | Cả quỹ đạo dừng, sao đó phồng lên. Rời ra thì quỹ đạo chạy lại | TC-04, 05, 11 |
| L3 | Bấm sao có tab (Từ vựng, Ngữ pháp, Trò chuyện, Tiến độ) | Sao bay ra giữa, nhấp nháy 2 lần, nở phủ màn, tab mới hiện. Vòng tròn ở thanh dưới trượt sang tab đó | TC-06, 07, 18 |
| L4 | Bấm sao Flashcard | Cùng hiệu ứng, rồi mở trang coming-soon (đè cả thanh dưới). Bấm quay lại thì về Home bình thường | TC-08 |
| L5 | Từ tab khác quay về Home | Home ở trạng thái thường: đủ 5 sao, không còn lớp phủ, quỹ đạo chạy tiếp | TC-09 |
| L6 | Bấm viên streak | Sang tab Tiến độ, chuyển bình thường (không có sao) | TC-14 |
| L7 | Tắt "Hiệu ứng ngôi sao" (MotionScope tắt) | Sao đứng yên, bấm là đổi tab ngay | TC-10 |
| L8 | Dùng bàn phím hoặc trình đọc màn hình | Đi qua 5 sao theo thứ tự cố định, đọc đúng tên | TC-11, 12 |

---

## 2. Bố cục

### 2.1 Khung tổng (từ trên xuống, trong body của `HomeShell`)

1. **Nền vũ trụ** (`SpaceBackdrop`): phủ toàn bộ body, kể cả phần ngoài cột 480 trên web. Không vẽ dưới thanh tab.
2. **Hàng trên** (giữ nguyên, chỉ chèn thêm viên streak): padding `Space.lg` hai bên, `Space.md` ở trên, cao 48.
   `[Avatar 48] [Space.sm] [Viên streak] ... [Nút sáng/tối 48] [Space.sm] [Cài đặt 48]`
3. **Sân khấu quỹ đạo** (`OrbitStage`): `Expanded` dưới hàng trên. Bề rộng tối đa `kContentMaxWidth` (480), căn giữa.
4. **Thanh tab** (`HomeNavBar`): giữ nguyên. Vòng tròn nhô lên 22 px vào body, nên sân khấu chừa 30 px ở đáy.

Bỏ hẳn: `StreakCard` dạng thẻ, giá sách, sàn, thảm, `UniReader`, bong bóng thoại.

### 2.2 Hình học sân khấu

Ký hiệu: `W` là bề rộng sân khấu (≤ 480), `H` là chiều cao sân khấu, toạ độ tính trong sân khấu.

| Đại lượng | Công thức |
|---|---|
| Chiều cao dùng được | `H' = H − 30` |
| Bán trục ngang quỹ đạo | `rx = W/2 − 56` (56 = nửa nhãn tối đa 104 + 4) |
| Tâm (cũng là tâm Uni) | `cx = W/2`, `cy = 0.46·H'` |
| Bán trục dọc | `ry = min(0.58·rx, cy − 44, H' − cy − 72)` |
| Kích thước Uni | `S = clamp(min(0.40·W, 0.30·H', (ry − 4)/0.46), 88, 184)` |
| Bán kính quả cầu Uni | `R = 0.46·S` (Uni dùng `orbit: false`) |
| Độ nghiêng quỹ đạo | xoay trong mặt phẳng `τ = −0.2 rad` (≈ −11.5°, đầu phải cao hơn), khớp kiểu nghiêng của `DreamySky` và quỹ đạo nhỏ của Uni |
| Bán kính sao gốc | `r0 = 30` (Ø60). Sao TO khi chuyển cảnh: `Rbig = clamp(0.22·min(bodyW, bodyH), 72, 104)` |

Vị trí sao i ở góc `θ`: điểm elip `(rx·cosθ, ry·sinθ)`, xoay `τ`, cộng `(cx, cy)`. Độ gần `d = sinθ` (`+1` là trước mặt, phía dưới Uni; `−1` là phía sau, phía trên Uni).

Ràng buộc `ry ≥ R + 4` (có trong công thức `S`): sao ở điểm xa nhất chỉ bị Uni che một phần, không bao giờ khuất hẳn.

Số đo tham chiếu (tester đối chiếu, sai số ±2 px):

| Khung | body | W | H' | rx | ry | cy | S (Uni) | Rbig |
|---|---|---|---|---|---|---|---|---|
| 375×812 web | 375×744 | 375 | 654 | 131.5 | 76 | 301 | 150 | 82 |
| 320×568 | 320×500 | 320 | 410 | 104 | 60 | 189 | 122 | 72 |
| 1440×900 web | 1440×832 | 480 | 742 | 184 | 107 | 341 | 184 | 104 |
| 812×375 ngang | 812×307 | 480 | 217 | 184 | 45 | 100 | 88 | 72 |

Ở 375×812, Uni có tâm toàn cục tại (187.5, 361) và tâm body tại (187.5, 372). Sao TO hiện ở tâm body.

### 2.3 Sao xa và sao gần: quyết định

| d (độ gần) | Tỉ lệ | Độ đậm | Thứ tự vẽ | Bấm được |
|---|---|---|---|---|
| `d < 0` (nửa sau) | `0.8 + 0.2·(d+1)/2` (nhỏ nhất 0.8, Ø48) | `0.75 + 0.25·(d+1)/2` (nhạt nhất 0.75) | sau Uni | **Có** |
| `d ≥ 0` (nửa trước) | đến 1.0 (Ø60) | đến 1.0 | trước Uni | Có |

- **Mọi sao luôn bấm được.** Uni bọc `IgnorePointer`, nên chạm vào phần sao bị Uni che vẫn trúng sao đó. Uni chỉ để trang trí, không có hành động.
- Vùng chạm mỗi sao: hình chữ nhật bao cả sao (cạnh tối thiểu 48) và nhãn bên dưới. Sao trước nằm trên sao sau nên thắng khi chồng nhau.
- Độ đậm làm bằng alpha của màu khi vẽ, không dùng widget `Opacity` (tránh saveLayer).
- **Nhãn luôn đọc được:** cả 5 nhãn nằm ở một lớp trên cùng (trên Uni), cỡ cố định, alpha 1, không co theo độ gần. Khi sao đi qua phía sau, nhãn của nó lướt qua phần trán Uni. Ở 375 px, nhãn nằm trong khoảng `cy−48` đến `cy−24`, cao hơn mắt Uni (`cy−8`).

### 2.4 Thứ tự lớp trong `OrbitStage`

1. Nửa sau đường quỹ đạo (nét elip 1.5 px, màu `orbitLine`)
2. Các sao `d < 0`, xếp theo `d` tăng dần
3. Uni (`IgnorePointer`, `ExcludeSemantics`)
4. Nửa trước đường quỹ đạo
5. Các sao `d ≥ 0`, xếp theo `d` tăng dần
6. Lớp nhãn và vòng focus (`IgnorePointer`, `ExcludeSemantics`; tên do nút sao cung cấp)

Bọc cả sân khấu trong `RepaintBoundary`. Nền tĩnh nằm ở boundary riêng.

---

## 3. Phong cảnh vũ trụ

Ý tưởng: Uni lơ lửng trên một mặt trăng. Mép trăng cong ở đáy, xa xa có hành tinh vành đai, mặt trăng nhỏ, hai đám tinh vân phẳng và bụi sao.
- **Chế độ sáng:** "vũ trụ ban ngày" kiểu sách tranh. Trời trắng oải hương, có dải nắng ấm phía chân trời, bụi sao là chấm mực tím nhạt.
- **Chế độ tối:** "đêm sâu". Trời tím than, bụi sao màu kem.

Hai bảng khác nhau về không khí (nắng ấm so với đêm), không phải đảo màu.

Vẽ bằng `CustomPainter`, hình phẳng, không blur. Bảng màu đặt trong `SpacePalette.of(context)` theo mẫu `LibraryPalette` cũ (màu minh hoạ, tách theo sáng/tối). `m = min(w, 600)`, trong đó w, h là kích thước canvas (cả body).

| Lớp | Hình | Vị trí / kích thước | Sáng | Tối |
|---|---|---|---|---|
| Trời | dải màu dọc 2 điểm | toàn canvas | `#ECE6FF` → `#FAF7FF` (= `background`) | `#100B20` → `#17122B` (= `background`) |
| Nắng chân trời | dải màu dọc | 28% dưới cùng, alpha 0 → 0.8 | `#FFE9DF` | không có |
| Tinh vân A | 4–5 hình tròn chồng nhau, bán kính 0.08–0.16·m | tâm (0.80w, 0.18h) | `#FFE3EE` α0.7 | `#2A2050` α0.8 |
| Tinh vân B | như trên | tâm (0.12w, 0.58h) | `#DCEBFF` α0.7 | `#1C2447` α0.8 |
| Hành tinh vành đai | đĩa + mảng tối hình lưỡi liềm lệch phải dưới + vành elip (2.2r × 0.6r, xoay −0.35 rad, nét 3 px; nửa sau vành vẽ trước đĩa) | tâm (0.18w, 0.16h), r = 0.045·m | đĩa `#FFD6E4`, mảng tối `#F5B8CF`, vành `#F5C95E` | đĩa `#4A3D80`, mảng tối `#3B3068`, vành `#F2A33A` (= `sun`) α0.75 |
| Trăng nhỏ | đĩa | (0.86w, 0.40h), r = 6 | `#FFE08A` (= `moon`) α0.9 | `#FFE08A` α0.85 |
| Mặt trăng chân trời | đường tròn lớn, bán kính 1.1·max(w, 600), lộ 88 px ở đáy canvas; 3–4 miệng hố elip dọc mép; nét mép trên 1.5 px | đáy body (thanh tab che phần dưới) | mặt `#E6DEFB`, hố `#DCD1F7`, mép `#D3C5F6` | mặt `#241D45`, hố `#1E1840`, mép `#3A3163` (= `line`) |
| Bụi sao | chấm r 1.2–2.0 + 10 sao 4 cánh (`sparklePath`, r 3–6); số lượng `clamp(w·h/5500, 40, 140)`, `Random(7)` cố định | toàn canvas | chấm `#B9A8EC` α0.5–0.9; sao 4 cánh `#CDBBFF` (= `sparkle`) và `#F5C95E` | chấm `#FFF3C4` (= `sparkle`) α0.4–0.9; sao 4 cánh `#FFF3C4` và `#B8A4FF` (= `primary`) |
| Đường quỹ đạo | elip theo 2.2, nét 1.5 px | trong `OrbitStage` | `#CDBBFF` α0.7 | `#FFF3C4` α0.22 |

- **Không dùng `DreamySky` ở Home.** Sao trời của nó cũng bay quanh Uni, dễ lẫn với 5 sao bấm được. Ở Home chỉ 5 sao chức năng chuyển động theo quỹ đạo; bụi sao chỉ nhấp nháy tại chỗ.
- Hai lớp:
  - `SpaceBackdrop` (tĩnh, chỉ vẽ lại khi đổi kích thước hoặc sáng/tối)
  - `SpaceTwinkle` (chỉ ~1/4 số bụi sao, vẽ lại theo đồng hồ)
- Khi đổi sáng/tối, bảng vũ trụ đổi ngay, không lerp, giống thư viện cũ. Chấp nhận được.

---

## 4. Năm ngôi sao

### 4.1 Hình dáng (`IconStar`, component mới, xem mục 10)

- Đường viền `moeStarPath(c, r, inner: 0.55)` (tròn cánh, mập hơn sao chuyển cảnh một chút để vừa icon), cánh trên hướng thẳng lên.
- Nền màu theo bảng 4.2. Viền `UniPalette.outline` `#4A3A78`: 2.5 px ở sao quỹ đạo, 3 px ở sao TO.
- Icon `CuteIcon(feature.icon)` cỡ `0.8·r`, màu `UniPalette.eye` `#34275F`, `backOpacity 0.3`.
- Điểm sáng nhỏ: một `sparklePath` r = 0.18·r, màu `#FFFFFF`, tại (−0.38r, −0.42r) so với tâm. Dùng cho nhấp nháy (mục 5).

### 4.2 Màu, icon, nhãn

Màu sao lấy từ đúng 5 tông của `UniPalette`: chế độ sáng dùng màu đậm (`oceanDeep`), chế độ tối dùng màu nhạt (`ocean`). Cách đổi này giống `primary` sáng/tối của `AppColors`.

| Thứ tự trên vòng | Mục | Icon | Nhãn hiện (vi / en) | Nền sáng | Nền tối |
|---|---|---|---|---|---|
| 0 | `vocabulary` | `bookOpenText` | Từ vựng / Vocabulary | `#B9A2FF` | `#CDBBFF` |
| 1 | `flashcards` | `cards` | Flashcard / Flashcards | `#6FCDA8` | `#B2E8D1` |
| 2 | `grammar` | `puzzlePiece` | Ngữ pháp / Grammar | `#F5C95E` | `#FFE9A6` |
| 3 | `conversation` | `chatsCircle` | Trò chuyện / Talk | `#7FB2F0` | `#B6D7FF` |
| 4 | `progress` | `plant` | Tiến độ / Progress | `#F594B4` | `#FFC4D6` |

- Nhãn hiện dùng `HomeTab.of(f)?.label(l) ?? f.title(l)`, tức tên ngắn của thanh tab. Riêng Flashcard dùng `featureFlashcards`.
- Tên đầy đủ (vd. "Nói chuyện với AI") và gợi ý chỉ dành cho trình đọc màn hình.

### 4.3 Nhãn

- Viên: cao 24, padding ngang `Space.sm`, bo `12`.
- Nền `c.surface` α0.92, viền 1 px `c.line`. Chữ `textTheme.labelMedium` (Nunito 14 w700) màu `c.textPrimary`.
- Rộng tối đa 104, 1 dòng, cắt bằng dấu "…" nếu quá dài. Cỡ chữ theo `textScaler` nhưng kẹp tối đa 1.3.
- Đặt cách đáy sao 4 px (`Space.xs`). Đáy sao tính là `tâm.y + 0.81·r_hiện`.

### 4.4 Tương phản (WCAG AA)

| Cặp | Sáng | Tối | Yêu cầu |
|---|---|---|---|
| Chữ nhãn trên viên nhãn | `#2B2147` / `#FFFFFF` ≈ 14.9:1 | `#F4F0FF` / `#221B3D` ≈ 14.4:1 | ≥ 4.5 |
| Icon `#34275F` trên nền sao | 6.0 (tím) / 6.9 (bạc hà) / 8.4 (chanh) / 6.0 (trời) / 6.1 (hồng) | ≥ 7.6 với cả 5 màu | ≥ 3 (đồ hoạ) |
| Ranh giới sao với trời | viền `#4A3A78` / trời `#ECE6FF` ≈ 8.0 | nền sao / trời `#100B20` ≥ 8 (sao xa α0.75 vẫn > 6) | ≥ 3 |

Viên nhãn bảo đảm tương phản dù phía sau là tinh vân, hành tinh hay Uni.

---

## 5. Chuyển động ở Home

| Thứ | Thông số |
|---|---|
| Uni bay | Lệch dọc `−6·sin(2π·t/4s)` px (biên độ ±6, chu kỳ 4 s) và nghiêng `0.03·sin(2π·t/6s)` rad. Chung một đồng hồ lặp 12 s để vòng lặp liền mạch. Tâm quỹ đạo **không** bay theo Uni. Hoạt ảnh nội tại của Uni (quay, chớp mắt) giữ nguyên |
| Quỹ đạo | Tuyến tính 40 s/vòng (≈ 9°/s, sao trước mặt chạy khoảng 16 px/s, từ phải sang trái). Sao i ở góc `θ(t) + i·72°`. Lần đầu mở app, `θ = 90°`, tức Từ vựng ở chính giữa phía trước. Góc được giữ trong `State` khi đổi tab hoặc đổi theme |
| Nhấp nháy sao | Mỗi sao co giãn `1 + 0.035·sin(2π(t/4s + i/5))`. Điểm sáng có alpha `max(0, sin(...))²`, mỗi sao lóe một lần mỗi 4 s, lệch nhau 0.8 s. Không có hào quang |
| Nhấp nháy bụi | ~1/4 số bụi sao: `α·(0.55 + 0.45·sin(2π(k·t/12s + φ)))`, `k ∈ {2, 3, 4}` (chu kỳ 6 / 4 / 3 s) |
| Hover (chuột) | Vào thì **cả quỹ đạo dừng ngay**, sao phồng lên 1.2 trong `Motion.quick` (160 ms) `easeOutBack`. Ra thì co về 1.0 trong `Motion.medium` (280 ms) `easeOutCubic`; quỹ đạo chạy lại sau 600 ms nếu không còn sao nào đang hover, giữ hoặc focus. Con trỏ `click` |
| Chạm giữ (cảm ứng) | Ấn xuống: dừng và phồng như hover, kèm `HapticFeedback.selectionClick`. Nhấc tay trên sao (kể cả sau khi giữ lâu) thì mở mục. Kéo ra ngoài hoặc huỷ thì co lại, quỹ đạo chạy lại sau 600 ms |
| Phản ứng của Uni | Khi có sao đang hover, giữ hoặc focus: `face = UniFace(joy: 0.6)`. Từ lúc bấm đến hết chuyển cảnh: `joy: 1`. Chuyển bằng `UniFace.lerp`, 280 ms `easeOut` |
| Focus bàn phím | Như hover (dừng và phồng). Thêm vòng tròn 2 px `c.primary` bán kính `r_hiện + 4`, vẽ ở lớp nhãn nên không bị Uni che |

Hiệu năng: dùng 2 controller, `_orbit` (40 s) và `_drift` (12 s). Mỗi frame chỉ dựng lại 5 `Positioned`. Tab Home không hiển thị thì `TickerMode` tự dừng các controller.

---

## 6. Chuyển cảnh khi bấm sao

### 6.1 Timeline (tổng 2000 ms = `Motion.star`)

`t` là tiến độ 0..1 trên 2000 ms. `C` là tâm body (vùng trên thanh tab). `p0`, `r0` là tâm và bán kính đang hiển thị của sao lúc bấm (đã nhân độ gần và độ phồng).

| Pha | ms | t | Diễn biến | Easing |
|---|---|---|---|---|
| **P1 Cất cánh** | 0–400 | 0–0.20 | Sao trên quỹ đạo ẩn đi; một bản sao y hệt xuất hiện cùng frame, cùng vị trí và cỡ, rồi bay theo cung Bézier bậc 2 từ `p0` đến `C`. Điểm điều khiển là trung điểm, nâng lên `min(80, |C−p0|/2)`. Bán kính `r0 → Rbig`. Sao xoay 0 → 72° (đúng một cánh, nên dừng lại vẫn thẳng). Nhãn của sao mờ đi trong 100 ms. Lớp phủ `c.background` α 0 → 0.6 phủ cảnh cũ. `HapticFeedback.lightImpact` lúc t = 0 | vị trí `easeInOutCubic`; bán kính `easeOutBack`; xoay `easeOutCubic`; lớp phủ `easeOut` |
| **P2 Nhấp nháy** | 400–1000 | 0.20–0.50 | 2 nhịp, mỗi nhịp 300 ms (`u` từ 0 đến 1). Cỡ `1 + 0.12·sin(πu)`; màu nền pha trắng `lerp(fill, #FFFFFF, 0.35·sin(πu))`; 5 sao 4 cánh nhỏ (r 7) hiện ở hướng 5 cánh, cách tâm `1.25·Rbig`, alpha `sin(πu)`, màu lần lượt `c.sparkle`, `c.moon`, `fill` | `sin` |
| **P3 Nở** | 1000–2000 | 0.50–1.00 | `g = (t−0.5)/0.5`. Bán kính tăng theo hàm mũ `Rbig·(Rcover/Rbig)^ease(g)`, với `Rcover` là `coverRadius` tính từ `C` với `inner 0.55`, ×1.08. Xoay thêm 0.5 rad. **Trang đích hiện bên trong hình sao** (ClipPath); ngoài sao vẫn là Home có lớp phủ. Sao đặc (nền, viền, icon) mờ dần trong 22% đầu của P3, tức hết vào ~1220 ms. Viền màu `fill` chạy theo mép, dày `5f+1`, alpha `0.9f`, `f = (1−g)^1.4`. Tia sao 4 cánh toả từ các cánh trong 1000–1600 ms (như `_paintSparkles`) | `easeInOutSine` (giống `StarTransition`); xoay `easeOutCubic` |
| **Đổi thanh tab** | 1000 | 0.50 | `HomeNavBar.current` chuyển từ Home sang tab đích. Vòng tròn trượt bằng lò xo sẵn có, khoảng 300 ms, xong khoảng 1300 ms | lò xo hiện có |
| **Kết** | 2000 | 1.0 | Bỏ clip và lớp phủ. Trang đích nhận chạm và semantics như bình thường. Pha về `idle`, hết khoá. Trình đọc màn hình thông báo tên mục | – |

Màu sao TO là màu của sao vừa bấm (bảng 4.2 theo theme hiện tại), icon cũng của mục đó. Không dùng mặt cười như sao chuyển trang thường, vì icon cho biết đang mở mục nào.

### 6.2 Điều hướng và kiến trúc

- **Điều hướng ngay lúc t = 0:**
  - Tab: gọi `context.go(tab.location)`.
  - Flashcard: gọi `context.push(AppRoutes.comingSoon('flashcards'))`.
  - Toàn bộ phần nhìn thấy do lớp hiệu ứng vẽ, nên URL và trạng thái router đúng ngay từ đầu.
- **`StarLaunch` / `StarLauncher`** (`lib/core/motion/star_launch.dart`, singleton theo mẫu `PointerTracker`).
  - Trước khi điều hướng, Home gọi `launch(...)` với: `origin` (toàn cục), `radius` (r0), `center` (tâm body toàn cục), `bigRadius`, `fill`, `icon`, `tag` (= `feature.name`).
  - Launcher giữ `pending` và `phase` (`idle` / `lift` / `twinkle` / `bloom`, dạng `ValueListenable`).
  - Nếu không bên nào kết thúc thì tự về `idle` sau 2600 ms (an toàn).
- **Tab:** sửa `FadeThroughStack` (đang là container của shell trong `router.dart`; router không cần đổi).
  - Khi `index` đổi mà có `pending` thì nhận nó và chạy chế độ sao thay cho fade-through.
  - Nhánh cũ (Home) vẫn hiện và vẫn chạy ticker đến hết P3.
  - Nhánh mới được layout nhưng bị clip rỗng ở P1–P2, rồi clip theo hình sao ở P3.
  - Lớp hiệu ứng nằm trong body, nên **thanh tab không bị phủ** và thấy rõ vòng tròn trượt.
  - Không có `pending` (bấm thanh tab, nút back trình duyệt) thì giữ fade-through 280 ms như cũ.
- **Flashcard:** sửa `StarTransition` (`star_page.dart`).
  - `initState` nhận `pending` nếu có. Khi chạy xuôi: vẽ P1–P3 theo `launch` thay cho pop/nghỉ/nở. Lớp phủ và sao vẽ trên route cũ; route này phủ cả thanh tab.
  - Khi chạy ngược (bấm quay lại): giữ hình học chuẩn hiện có, gốc là `launch.origin`, màu và icon của sao, 1200 ms. Sao thu về đúng chỗ của nó trên quỹ đạo.
  - Không có `pending` thì hành vi y như cũ; `star_transition_test.dart` phải pass mà không sửa test.
- **Dùng chung:**
  - Tách phần hình học "nở" của `_StarFrame` (`coverRadius`, bán kính hàm mũ, tia sao) thành hàm public trong `star_launch.dart`. `StarTransition` thường và cả hai chế độ launch cùng gọi.
  - `StarLaunchLayer` vẽ lớp phủ, sao bay/nháy/đặc (dùng `IconStar`), viền và tia, đồng thời cấp clipper cho nội dung mới.
- **Trang đích phải có nền đục** (Scaffold có màu nền); `PageShell` đã đạt.

### 6.3 Chặn bấm lặp

- Khi `phase != idle`:
  - `HomeShell` bọc Scaffold (body và thanh tab) trong `AbsorbPointer`.
  - `onSelect` của thanh tab và hành động kích hoạt sao (cả Enter/Space) đều `return` sớm.
- Nếu `index` đổi lần nữa giữa chừng (vd. nút back trình duyệt): huỷ hiệu ứng, hiện ngay nhánh mới, `phase = idle`.

### 6.4 Quay lại Home

- Sao bị ẩn được xác định bằng `phase != idle && pending.tag == feature.name`. Về `idle` là sao tự hiện lại đúng chỗ cũ (quỹ đạo đã dừng từ lúc ấn).
- Lúc bắt đầu chuyển cảnh, xoá trạng thái hover, giữ, focus của sân khấu, vì sự kiện rời chuột có thể không tới.
- Uni về `UniFace.neutral`.
- Lớp phủ không thuộc Home, nên quay về không còn lớp phủ nào.

---

## 7. Viên streak (`StreakPill`, thay `StreakCard`)

| | |
|---|---|
| Vị trí | Hàng trên, ngay sau avatar, cách `Space.sm` |
| Kích thước | Cao 40, nằm giữa hàng 48 (vùng chạm cao 48), bo 20. Padding ngang `Space.md` |
| Kiểu | Nền `c.surface` α0.92, viền 1.5 px `c.line` (giống `RoundIconButton`), `InkWell` |
| Nội dung | `[lửa 20] 6 ["3 ngày"] 8 [vạch 1×16 c.line] 8 [vòng tiến độ 16, nét 2.5] 6 ["1/3"]` |
| Chữ | "3 ngày" là `labelMedium`, `c.textPrimary`, key mới `streakShort`. "1/3" là `labelMedium`, `c.textSecondary`, chỉ là số nên không cần l10n |
| Màu | Lửa `c.sun` khi streak > 0, `c.textMuted` khi bằng 0. Vòng tiến độ `c.primary` trên `c.primarySoft`, chạy 900 ms `easeOutCubic` như thẻ cũ |
| Màn hẹp | Nếu chỗ trống < 150 px (vd. 320 px): chỉ hiện lửa và "0 ngày" |
| Bấm | `openFeature(progress)`: sang tab Tiến độ, chuyển bình thường, không có sao |
| Tooltip | `openProgress` |

Chữ thật (vi):
- Hiện "0 ngày" và "0/3".
- Trình đọc màn hình đọc "Chưa có chuỗi ngày. Mục tiêu hôm nay: 0/3 hoạt động", gợi ý "Xem tiến độ".

Chữ thật (en):
- Hiện "0 days" và "0/3".
- Trình đọc đọc "No streak yet. Today's goal: 0 of 3 activities", gợi ý "See your progress".

---

## 8. Trạng thái

| Trạng thái | Hiển thị |
|---|---|
| Đang tải hồ sơ | Không có spinner. Avatar dùng chỗ trống mặc định của `UserAvatar`; Uni dùng tông `lavender`; mục tiêu lấy `UserProfile.defaultDailyGoal`. Có hồ sơ thì đổi tông Uni ngay, không hoạt ảnh |
| Rỗng (streak 0, chưa làm gì) | "0 ngày", lửa màu `textMuted`, vòng tiến độ 0 |
| Lỗi tải hồ sơ hoặc mất mạng | Giống đang tải. Home không hiện lỗi; lỗi do màn Hồ sơ báo. 5 sao vẫn bấm được (không cần mạng) |
| Thành công (mở mục) | Theo timeline 6.1. Kết thúc với tab đích, vòng tròn ở tab đó |
| Không đủ quyền | Không áp dụng: Home chỉ vào được khi đã đăng nhập. Hết phiên thì router đưa về `/welcome` như hiện tại |

---

## 9. Giảm chuyển động, trợ năng, cỡ màn

### 9.1 MotionScope tắt (cài đặt "Hiệu ứng ngôi sao")

- Quỹ đạo đứng yên ở `θ = 90°`: Từ vựng trước giữa, Flashcard trái, Ngữ pháp sau trái, Trò chuyện sau phải, Tiến độ phải. Với `ry ≥ R + 4`, không sao nào nằm sau Uni.
- Uni không bay (đồng hồ nội tại của Uni cũng tự dừng). Không nhấp nháy sao, không nhấp nháy bụi. Không còn controller lặp nào chạy.
- Hover, giữ, focus: phồng 1.1 tức thì, không tween, kèm vòng 2 px `c.primary`.
- Bấm sao có tab: không bay, không nháy, không lớp phủ. Đổi tab ngay trong 1 frame (như `FadeThroughStack` khi tắt hiệu ứng), vòng tròn nhảy thẳng tới tab. Không đặt `pending`.
- Bấm Flashcard: `push` như thường; `StarTransition` dùng `FadeTransition` sẵn có.

### 9.2 Bàn phím

- Thứ tự Tab:
  1. Hàng trên: avatar, viên streak, sáng/tối, cài đặt
  2. 5 sao theo thứ tự vòng: Từ vựng, Flashcard, Ngữ pháp, Trò chuyện, Tiến độ
  3. Thanh tab
- Sân khấu là `FocusTraversalGroup` với `OrderedTraversalPolicy` và `NumericFocusOrder(i)`, vì vị trí sao thay đổi liên tục.
- Mỗi sao là `FocusableActionDetector`; `ActivateIntent` (Enter/Space) mở mục như bấm. Có focus thì quỹ đạo dừng (mục 5).

### 9.3 Trình đọc màn hình

- Sân khấu là `Semantics(container: true, label: homeStarsLabel)`. Vi: "Chọn phần muốn học".
- Mỗi sao là `Semantics(button: true, label: f.title(l), hint: f.hint(l), sortKey: OrdinalSortKey(i))`. Vi: "Từ vựng, Học từ theo chủ đề"; "Flashcard, Ôn lại từ đã học"; "Ngữ pháp, Trắc nghiệm vui"; "Nói chuyện với AI, Luyện nói theo lượt"; "Tiến độ, Xem bạn tiến bộ".
- Uni, nền, nhãn hiện và lớp hiệu ứng: không có nút semantics.
- Khi `MediaQuery.accessibleNavigationOf(context)` bật: quỹ đạo đứng yên như 9.1, để khung focus của trình đọc không trôi. Hiệu ứng chuyển cảnh vẫn theo MotionScope.
- Kết thúc chuyển cảnh: thông báo tên mục (`f.title(l)`) bằng API announce của `SemanticsService`, theo phiên bản Flutter đang dùng.

### 9.4 Cỡ màn

- Kiểm tối thiểu ở 320×568, 375×812, 812×375 (ngang), 1440×900. Không overflow, không exception.
- Trên web rộng, nền phủ toàn cửa sổ; sân khấu và thanh tab giữ trong 480.

---

## 10. File dự kiến

### Tạo

| File | Nội dung | Lý do tạo mới |
|---|---|---|
| `lib/features/home/presentation/widgets/space_backdrop.dart` | `SpacePalette` (màu cảnh + màu 5 sao theo sáng/tối), `SpaceBackdrop` (tĩnh), `SpaceTwinkle` | Thay `library_backdrop.dart` |
| `lib/features/home/presentation/widgets/orbit_stage.dart` | `OrbitStage`: hình học 2.2, Uni, 5 nút sao, nhãn, hover/giữ/focus, gọi `StarLauncher.launch`. Key test: `OrbitStage.starKey(f)` = `ValueKey('home-star-<name>')`, `OrbitStage.uniKey` | Thay `library_stage.dart` |
| `lib/features/home/presentation/widgets/streak_pill.dart` | `StreakPill`, key `ValueKey('home-streak')` | Thay `streak_card.dart` (đổi hẳn dạng) |
| `lib/core/widgets/icon_star.dart` | `IconStar`: sao moe có icon, nhận `radius`, `fill`, `icon`, `rotation`, `alpha`, `glint` | Chưa có widget nào vẽ sao 5 cánh kèm icon. Painter của `StarTransition` là private và vẽ mặt. Cần dùng chung cho quỹ đạo và cả hai lớp hiệu ứng |
| `lib/core/motion/star_launch.dart` | `StarLaunch`, `StarLauncher`, hình học P1–P3, `StarLaunchLayer` | Một nguồn duy nhất cho chuyển tab và mở trang, để hai đường giống hệt nhau |
| `test/home_space_test.dart` | TC-01..05, 09..14, 17..19 | |
| `test/star_launch_test.dart` | TC-06..08 (chụp pixel theo mốc ms, như `star_transition_test.dart`) | |

### Sửa

- `lib/features/home/presentation/home_screen.dart`: bố cục mới (nền vũ trụ, hàng trên có viên streak, `OrbitStage`); `openFeature` gọi `launch` rồi `go`/`push`.
- `lib/features/home/presentation/home_shell.dart`: `AbsorbPointer` khi đang chuyển cảnh; chặn `onSelect`; giữ `HomeNavBar.current = home` đến 1000 ms (pha `lift`/`twinkle`).
- `lib/core/motion/fade_through_stack.dart`: thêm chế độ sao (6.2).
- `lib/core/motion/star_page.dart`: chế độ launch; tách hàm "nở" dùng chung. Hành vi cũ không đổi.
- `lib/core/widgets/uni.dart`: bỏ `paintUniGlobe` (chỉ `uni_reader.dart` dùng) và sửa comment nhắc `UniReader`.
- `lib/core/widgets/sparkle.dart`: sửa comment "Uni's book" (chỉ là chữ).
- `lib/l10n/app_vi.arb`, `lib/l10n/app_en.arb`; sinh lại `app_localizations*.dart` bằng gen-l10n.

### Xoá (sau khi grep xác nhận không còn ai dùng; hiện chỉ `library_stage.dart` dùng)

- `lib/features/home/presentation/widgets/library_stage.dart`
- `lib/features/home/presentation/widgets/library_backdrop.dart`
- `lib/features/home/presentation/widgets/shelf_book.dart`
- `lib/features/home/presentation/widgets/streak_card.dart`
- `lib/core/widgets/uni_reader.dart`
- `test/uni_reader_test.dart`
- `lib/core/widgets/speech_bubble.dart`: không còn ai dùng; xem mục 12.

### l10n

| Key | vi | en | Ghi chú |
|---|---|---|---|
| `streakShort` (mới) | `{count} ngày` | `{count, plural, =1{1 day} other{{count} days}}` | placeholder `count: int` |
| `openProgress` (mới) | Xem tiến độ | See your progress | tooltip và gợi ý của viên streak |
| `homeStarsLabel` (mới) | Chọn phần muốn học | Choose what to learn | nhãn nhóm sao |
| `uniReadingLabel` (xoá) | | | chỉ `library_stage` dùng |
| `uniAsk` (xoá) | | | chỉ `library_stage` dùng |

---

## 11. Tiêu chí nghiệm thu

Mặc định: `MotionScope` bật, locale `vi`, theme sáng. Đo bằng widget test, `tester.view` đặt khung tương ứng.

| TC | Kiểm | Đạt khi |
|---|---|---|
| TC-01 | Bố cục 375×812 | Tâm Uni x = 187.5 ±1; cỡ Uni 150 ±2. Có đủ 5 `home-star-*`, nhãn đúng "Từ vựng", "Flashcard", "Ngữ pháp", "Trò chuyện", "Tiến độ". Không còn `UniReader`, `ShelfBook`, `StreakCard` trong cây |
| TC-02 | Vùng chạm | Mọi `home-star-*` có kích thước ≥ 48×48 ở mọi góc quỹ đạo (lấy mẫu 8 thời điểm trong 40 s) |
| TC-03 | Quay | Sau 5 s, tâm sao Từ vựng dời ≥ 20 px; sau đúng 40 s về chỗ cũ ±1 px |
| TC-04 | Hover | Chuột vào sao: sau 200 ms tỉ lệ 1.2 ±0.02; vị trí 5 sao đứng yên trong 2 s tiếp. Chuột ra: sau 600 ms + 1 s, vị trí đã đổi |
| TC-05 | Chạm giữ | Ấn giữ 1 s: phồng 1.2, quỹ đạo đứng yên. Kéo ra ≥ 40 px rồi nhả: không mở mục, location vẫn `/home` |
| TC-06 | Bấm Từ vựng | Ngay sau bấm: location `/learn/vocabulary`, sao Từ vựng trên quỹ đạo bị ẩn. 400 ms: tâm sao bay cách tâm body ≤ 2 px, bán kính `Rbig` ±2 (82 ở 375×812). 550 ms: bán kính ≈ 1.12·Rbig ±3. 999 ms: tâm vòng tròn thanh dưới vẫn ở ô Home ±1 px. 1400 ms: vòng tròn cách ô Từ vựng ≤ 3 px. 1500 ms: pixel tại tâm body là nền trang Từ vựng, pixel (4, 4) **không** phải nền trang đó. 2000 ms + 1 frame: pixel (4, 4) là nền trang Từ vựng, `phase == idle` |
| TC-07 | Chặn bấm lặp | Lúc 500 ms, bấm vào ô Ngữ pháp trên thanh tab, vào chỗ sao Ngữ pháp, và nhấn Enter. Sau khi ổn định: location vẫn `/learn/vocabulary`, `onSelect` không chạy |
| TC-08 | Flashcard | Bấm: location `/home/soon/flashcards`. 400 ms: pixel tại `C + (0, −0.75·Rbig)` (trong cánh trên, ngoài icon) là `#6FCDA8` ±3. Sau 2000 ms: `ComingSoonScreen` hiện đủ. Bấm quay lại, chờ ổn định: Home có đủ 5 sao alpha 1, pixel (4, 4) là màu trời (không có lớp phủ) |
| TC-09 | Quay về Home | Sau TC-06, bấm ô Home: 5 sao đều hiện; không có `StarLaunchLayer` trong cây; Uni `face == neutral`; sau 1.6 s quỹ đạo đã quay |
| TC-10 | Giảm chuyển động | Vị trí sao không đổi sau 10 s; `pumpAndSettle()` kết thúc được, không hết giờ (không có hoạt ảnh lặp). Bấm Từ vựng: sau 1 `pump()`, location và vòng tròn đều ở Từ vựng, không có `StarLaunchLayer` |
| TC-11 | Bàn phím | Nhấn Tab lần lượt: avatar, streak, sáng/tối, cài đặt, rồi 5 sao đúng thứ tự vòng, rồi thanh tab. Sao có focus làm quỹ đạo dừng và có vòng 2 px `primary`. Enter trên sao Ngữ pháp chạy chuyển cảnh tới `/learn/grammar` |
| TC-12 | Semantics | 5 nút đúng label và hint (mục 9.3), đúng thứ tự `sortKey`. Uni không có node. Nhóm có label "Chọn phần muốn học". Viên streak đọc như mục 7 |
| TC-13 | Sáng/tối | Pixel (4, 4) màu trời đầu: sáng `#ECE6FF`, tối `#100B20`, ±3 mỗi kênh. Pixel tại tâm sao Từ vựng + `(0, −0.75·r)` (trong cánh trên, ngoài icon) lúc mới mở: sáng `#B9A2FF`, tối `#CDBBFF`, ±6 |
| TC-14 | Viên streak | Cao 40 ±1, nằm trong hàng trên. Bấm: location `/learn/progress`, không có `StarLaunchLayer`. Ở 320 px chỉ có lửa và "0 ngày" |
| TC-15 | Tương phản | Đúng màu bảng 4.2–4.4 (kiểm code, không cần đo) |
| TC-16 | Không vỡ cũ | `star_transition_test.dart`, `home_nav_bar_test.dart`, `uni_test.dart` pass, không sửa test |
| TC-17 | Cỡ màn | 320×568, 375×812, 812×375, 1440×900: không overflow, không exception; số đo khớp bảng 2.2 ±2 |
| TC-18 | Sao phía sau | Lúc một sao có `d < −0.9`, bấm vào tâm sao (kể cả điểm nằm trong hình Uni): mở đúng mục đó |
| TC-19 | Trạng thái | Hồ sơ đang tải hoặc lỗi: Home dựng được, 5 sao bấm được, viên streak hiện "0 ngày" và "0/3" |

---

## 12. Điểm cần b chọn

1. **Viên streak:** đặt ngay sau avatar (**đề xuất**) hay thành hàng riêng ở giữa, dưới hàng trên (tốn khoảng 48 px của vũ trụ).
2. **Lúc vòng tròn thanh dưới trượt:** khi sao bắt đầu nở, 1000 ms (**đề xuất**, khớp lúc tab mới lộ ra), hay ngay khi bấm.
3. **`speech_bubble.dart`:** xoá vì không còn ai dùng (**đề xuất**), hay giữ để sau Uni nói chuyện.
4. **Web rộng:** quỹ đạo giữ trong 480 px như thanh tab (**đề xuất**), hay nới tới 640 px cho màn desktop.
5. **Tổng thời lượng:** 2000 ms (**đề xuất**, bằng `Motion.star`), hay 2400 ms (P3 dài thêm 400 ms) nếu b muốn chậm hơn nữa.

### Đã chốt với người dùng (thay cho các đề xuất ở trên)

1. Viên streak: đặt ngay sau avatar, cùng hàng trên.
2. Vòng tròn thanh dưới trượt lúc sao bắt đầu nở (1000 ms).
3. Giữ `lib/core/widgets/speech_bubble.dart`. Xoá các file thư viện như mục 10.
4. Web rộng: quỹ đạo giữ trong 480 px như thanh tab.
5. **Tổng thời lượng 2400 ms**: P1 0–400, P2 400–1000 giữ nguyên; P3 nở 1000–2400 (dài 1400 ms). Hằng số riêng cho hiệu ứng này (ví dụ `Motion.starLaunch = 2400ms`), không đổi `Motion.star` của `StarPage`. Mốc an toàn tự mở khoá 3000 ms. Các mốc TC tính theo P3 mới (`g = (t_ms − 1000) / 1400`), hết hiệu ứng ở 2400 ms.
