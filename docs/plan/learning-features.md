# Plan: Feedback, Streak, Từ vựng, Flashcard, Quiz

> Viết ngày 2026-12-20, tiếp nối `docs/plan/ai-conversation.md` (mục 7, chức năng 1–5). Phần Hội thoại AI đã xong.
> Luật làm việc giữ nguyên như mục 0 của file đó: hỏi trước mỗi bước, mỗi bước một commit nhỏ, `check_secrets` sạch, `flutter analyze` + `flutter test` (và `npm test` trong `worker/` nếu đụng tới) sau mỗi bước, liệt kê file tạo/sửa/xoá.

---

## Tiến độ (checkpoint 2026-12-26)

Q1–Q6 ở mục 0 đã được duyệt theo đề xuất. Nhánh `feat/streak`: đủ 5 tính năng, đã commit, push và gộp vào `main` ngày 2026-12-23 (fast-forward tới `7f5feda`) và lần nữa ngày 2026-12-26 (trang Chat mới, nền Uni). Trang Tiến độ đã commit và push. Cả 5 ngôi sao ở Home giờ đều mở ra trang thật.

| Tính năng | Trạng thái | Ghi chú |
|---|---|---|
| A. Hoạt động học + Streak + Mục tiêu ngày | **Xong** | Commit `4761eeb` (plan) và `a5182ca` (tính năng). SQL `activities` + RPC đã chạy trên Supabase nhóm. tester-senior test 2 vòng trên emulator Android: đạt. `flutter analyze` sạch, 90/90 test. |
| B. Tổng kết hội thoại | **Xong** | Commit `de0f99c` (Worker, SQL) và `294467b` (app). SQL đã chạy trên Supabase nhóm. Worker có `/v1/feedback` đã deploy ngày 2026-12-21 (bản `23a83217`). Đã thử 2 buổi nói với Gemini thật, tổng kết đúng và lưu được. Trên emulator Android với AI và Supabase thật (2026-12-22, gõ chữ): chat, sửa lỗi, tổng kết đều chạy. |
| C. Từ vựng | **Xong, chờ duyệt từ** | Commit `294467b`. 400 từ, 20 chủ đề × 20 từ: Mới bắt đầu 200, Trung cấp 100, Nâng cao 100. Do AI soạn, **chờ người dùng duyệt** (`assets/content/vocabulary.json`). Tab lọc theo trình độ, mở ra ở mức trong Hồ sơ. Lưu từ lên Supabase đã thử được (từ màn tổng kết). |
| Trình độ người học (thêm ngoài plan) | **Xong** | Commit `294467b`. Chọn Mới bắt đầu / Trung cấp / Nâng cao trong Hồ sơ, gửi cho AI ở cả hội thoại và tổng kết. Cùng 2 câu nói, mức Nâng cao cho câu hỏi dài hơn và từ khó hơn (`pitch` so với `hobby`). |
| Giao diện mới (thêm ngoài plan) | **Xong** | Commit `294467b`. Đã xem trên web và emulator Android (Từ vựng, danh sách tình huống, chat, mic; chưa mở tổng kết). Uni ở mọi trang theo màu trong Hồ sơ. Từ vựng, Trò chuyện và trang chưa mở theo `docs/design/learning-pages.md`: bỏ tiêu đề lớn, Uni không còn ở giữa. (Chòm sao 20 sao và danh sách tình huống đã thay ngày 2026-12-23, xem dòng cuối bảng.) Ngữ pháp, Flashcard, Tiến độ làm sau theo cùng bản vẽ. |
| D. Flashcard | **Xong** | Commit `e0dbbba`, người dùng đã duyệt. Trang kho (hai chồng thẻ), phiên ôn (lật, vuốt, nút, phím), trang cuối phiên. Đã thử trên web và emulator Android ở chế độ local; với Supabase mới thử đọc. |
| E. Quiz ngữ pháp | **Xong, chờ duyệt câu hỏi** | Commit `e0dbbba`, người dùng đã duyệt màn hình. 50 câu, 8 chủ điểm, do AI soạn (`assets/content/grammar.json`). Đã thử trên web và emulator Android ở chế độ local; với Supabase mới thử đọc. |
| Trang Tiến độ (ngoài đợt này, chức năng 6 của plan cũ) | **Xong** | Commit `59fec84`, người dùng đã duyệt. Streak, mục tiêu hôm nay, lịch 35 ngày, số từ đã lưu theo mức. Không cần SQL mới. Đã xem trên web (320, 375, 1280 px, sáng/tối, vi/en), emulator Android ở chế độ local, và trên web với dữ liệu Supabase thật. |
| Chỉnh giao diện chat, Trò chuyện, quiz (thêm ngoài plan) | **Xong** | Commit `54b8896`, người dùng đã duyệt. Uni đứng cạnh mỗi lượt nói như Messenger, mic ra giữa, sao xoay một vòng khi trả lời đúng. Đã xem trên web và emulator Android ở chế độ local (danh sách, chat, mic bật/tắt, gõ chữ, sao xoay). **Chưa thử nói ra tiếng** (vòng đỏ quanh mic nở theo giọng). |
| Ngôi sao chủ đề, vào thẳng chat, nút bàn phím (thêm ngoài plan) | **Xong** | Commit `7f26d64`, người dùng đã duyệt trên web. Mỗi chủ đề Từ vựng là một ngôi sao vàng có icon, vàng đậm dâng từ đáy lên theo số từ đã lưu (bỏ 20 hình chòm sao vẽ tay). Bỏ màn chọn tình huống và 4 tình huống, chỉ còn Free talk: tab Trò chuyện và ngôi sao ở Home mở thẳng chat toàn màn hình `/talk`, quay lại về đúng tab cũ. Chữ "Type instead" thành nút bàn phím bên trái mic. Đã xem trên web và emulator Android bản Supabase (2026-12-23): lưới sao, trang chủ đề, trang một từ, tab Trò chuyện vào thẳng chat, nút bàn phím mở ô gõ, quay lại về đúng trang cũ; logcat không lỗi. Sau đó bỏ Uni đứng cạnh ngôi sao chủ đề (vướng mắt), đã xem lại trên Android. Worker vẫn giữ 4 tình huống cũ (app không gửi nữa), dọn ở lần deploy sau. |
| Trang Chat mới, nền Uni mờ xoay (thêm ngoài plan) | **Xong** | Commit `bb3cdfc`, người dùng đã duyệt trên web. Chat theo mẫu ELSA người dùng gửi: đầu trang có Uni và trạng thái, bong bóng viền tím xanh, ảnh hoặc chữ cái đầu của người học, thanh dưới là bàn phím, mic, X; cả hai nút X mở tổng kết. Mọi trang học có Uni to, mờ ở nền, xoay từng đợt kiểu meme OIIA; tắt "Hiệu ứng ngôi sao" trong Cài đặt thì đứng yên. Đã xem trên emulator Android bản Supabase (2026-12-26): Từ vựng, Ngữ pháp, Tiến độ, Chat, bảng hướng dẫn, ô gõ chữ; khoảng 59 hình/giây, không rớt khung hình, logcat không lỗi. Lúc xem tìm ra vệt tối ở bốn phía của Uni (chỉ có trên Android), đã sửa ở `0da2853`. Trang ôn thẻ mới xem trên web. Chưa làm nhập vai (Roleplay): cần sửa prompt và deploy Worker. |

Ngoài plan, cùng nhánh: `70b08c1` viên streak trên Home không cắt chữ nữa; `039c103` header chat hiện "Practice mode: no AI" khi app build không có `AI_WORKER_URL`.

**SQL mới đã chạy ngày 2026-12-21 trên Supabase nhóm** (`profiles.level`, `conversations`, `user_words`), đã thử quyền và RLS: chỉ đọc và thêm được dữ liệu của mình, từ trùng bị chặn, trình độ lạ bị chặn. Dựng project Supabase khác thì chạy cả `supabase/schema.sql` trước khi dùng app.

**SQL của D, E đã chạy ngày 2026-12-21 trên Supabase nhóm**: quyền sửa `status`, `last_reviewed_at` của `user_words`, và bảng `quiz_attempts`. Đã kiểm quyền và RLS bằng cách đọc catalog; app bản Supabase đọc được cả hai bảng. **Chưa có lần ghi thật nào** (chấm thẻ, lưu lượt quiz): lúc commit, bảng `quiz_attempts` còn trống và chưa thẻ nào được chấm.

**Lỗi tester-senior tìm ra ngày 2026-12-21, đã sửa và có test:** mở lại cùng tình huống ngay sau khi thoát thì chat đứng và mic còn mở; tổng kết sập khi phiên đăng nhập làm mới; lỗi TLS làm tổng kết chờ mãi; web: kết thúc lúc mic đang mở thì mic không tắt (kiểm bằng Node với mic giả); khen "không có lỗi" khi câu cuối chưa được chấm. Sửa thêm nghĩa của `look like` và ví dụ của `headline`.

**Còn tồn (không chặn):**
- Từ vựng, tester đề nghị xem lại: `beverage`, `apply for`, `accommodation`, `overtime`, và khoảng 10 ví dụ nối hai câu bằng dấu phẩy ("Get dressed quickly, we are late!").
- Bấm nhanh hai lần nút "Xong" ở tổng kết thì cú bấm thứ hai trúng thanh tab bên dưới.
- Mức của từng chủ đề do AI tự xếp, chưa đối chiếu với danh sách từ chuẩn nào (CEFR).
- Câu hỏi ngữ pháp chưa chia theo trình độ, và chưa có ai ngoài AI đọc lại.
- Ở trang cuối phiên ôn, bấm dư một lần "Đã nhớ" sẽ trúng nút "Ôn lại" nằm cùng chỗ.
- Chế độ Supabase đã thử đầu-cuối trên web (đăng nhập, hồ sơ, hội thoại, tổng kết, lưu từ, streak 5/10 đúng). Trên Android đã thử hồ sơ, hội thoại gõ chữ và tổng kết; chưa thử đăng nhập mới, lưu từ và nói ra tiếng.
- Gemini đôi khi bỏ sót lỗi trong lúc nói ("play very good" không bị tô ở một lần thử), phần "cách nói tự nhiên hơn" của tổng kết vẫn sửa thành "very well".
- Thanh trượt mục tiêu có 49 vạch chia, trông hơi dày.
- Chưa nghe TalkBack thật; mới kiểm cây accessibility.
- Có từ trước: hàng chọn màu Uni trong Hồ sơ tràn 8px ở màn ~320dp.

**Kiểm tra lúc commit B, C:** `flutter analyze` sạch, 121/121 test app, 8/8 test Worker, `check_secrets` sạch.
**Kiểm tra lúc commit D, E:** `flutter analyze` sạch, 130/130 test app, `check_secrets` sạch. Worker không đụng tới.
**Kiểm tra lúc commit trang Tiến độ:** `flutter analyze` sạch, 138/138 test app, `check_secrets` sạch. Worker không đụng tới.
**Kiểm tra lúc commit chỉnh giao diện (`54b8896`):** `flutter analyze` sạch, 143/143 test app, `check_secrets` sạch. Worker không đụng tới.
**Kiểm tra lúc commit `7f26d64`:** `flutter analyze` sạch, 142/142 test app (gộp 2 test tình huống cũ thành 1 test tab Trò chuyện), `check_secrets` sạch. Worker không đụng tới.
**Kiểm tra lúc commit `bb3cdfc` và `0da2853`:** `flutter analyze` sạch, 144/144 test app (thêm 2 test vòng xoay của Uni), `check_secrets` sạch. Worker không đụng tới.

**Bảo mật trước release (2026-12-22, code xong, commit `8249479`):**
- Giới hạn gọi AI theo từng tài khoản trong Worker: 15 lần/phút, 100 lần/ngày. Đã thử bằng `wrangler dev`: gửi 20 lượt cùng lúc thì đúng 15 lượt qua. Đã deploy ngày 2026-12-22 (bản `78240312`); đã thử trên server thật bằng tài khoản thật: chat, sửa lỗi và tổng kết đều chạy; yêu cầu không đăng nhập bị từ chối. Mức chặn 15/100 mới chỉ thử trên máy.
- Mật khẩu mới cần 8 ký tự trong app; người có mật khẩu cũ ngắn hơn vẫn đăng nhập được. **Chưa đổi** trên Supabase (đang là 6): tài khoản Kien không có quyền sửa cài đặt đăng nhập, Minh phải làm hoặc nâng quyền.
- Quên mật khẩu và xác nhận email: app có đủ màn hình, còn chờ nối mail trên Supabase (README, mục "Gửi mail thật"). Server đang tắt *Confirm email*.
- Kiểm tra: 139/139 test app, 10/10 test Worker, `flutter analyze` và `check_secrets` sạch.
- Release (đưa web lên mạng, phát hành APK) chỉ làm khi người dùng bấm nút xác nhận.

**Việc tiếp theo:** nói thử bằng mic trên Chrome; Minh đổi mức mật khẩu và nối mail trên Supabase theo README; chấm thử một thẻ và làm một lượt quiz bằng tài khoản thật; duyệt 50 câu ngữ pháp và 400 từ; nói thử ra tiếng trên điện thoại thật; dọn 4 tình huống cũ trong Worker ở lần deploy sau; quyết định có làm nhập vai (Roleplay) trong Chat không.

---

## 0. Cần chốt trước khi làm

| # | Câu hỏi | Đề xuất | Khác plan cũ ở chỗ |
|---|---|---|---|
| Q1 | Thứ tự làm | **A Streak → B Feedback → C Từ vựng → D Flashcard → E Quiz** | Plan cũ để Feedback trước Streak. Đổi vì tính năng nào cũng ghi hoạt động: làm `ActivityLogger` trước thì khỏi quay lại sửa. |
| Q2 | Nội dung học (từ vựng, câu quiz) để đâu | **File JSON trong `assets/content/`**, gói theo app | Plan cũ: bảng `topics`, `words`, `grammar_questions` trên Supabase. JSON chạy được cả ở chế độ local, offline, không phải viết 2 bản repository, không cần SQL seed. Đổi nội dung thì phải ra bản app mới (chấp nhận được lúc này). |
| Q3 | Kho từ của người học | **Một bảng `user_words` chứa luôn nội dung thẻ** (word, ipa, định nghĩa, ví dụ) | Plan cũ: `user_words` trỏ tới `word_id`. Từ lấy từ Feedback do AI sinh ra, không có trong danh sách từ có sẵn, nên phải lưu nguyên nội dung. |
| Q4 | Lỗi trong tổng kết hội thoại lấy từ đâu | **Gom từ các lượt đã bắt lỗi** (`UserTurn.corrections`), AI chỉ sinh cách nói hay + từ vựng | Plan cũ cho AI làm cả danh sách lỗi. Gom lại vừa khớp đúng chỗ tô đỏ trong chat vừa tiết kiệm quota. |
| Q5 | Streak tính ở đâu | **Hàm Dart thuần** chạy trên số hoạt động theo ngày; Supabase chỉ trả số đếm theo ngày qua RPC | Plan cũ: hàm SQL tính streak. Một bản logic cho cả 2 chế độ, test bằng unit test. |
| Q6 | Ôn flashcard | **Giữ đơn giản như plan cũ**: `learning`/`known`, vuốt phải nhớ, vuốt trái chưa nhớ. Chưa làm lặp lại ngắt quãng (SRS). | Không đổi. |

---

## 1. Hiện trạng liên quan

- Bảng Supabase duy nhất: `profiles` (có `daily_goal`, mặc định 10, khoảng 1–50).
- `StreakPill` trên Home đang truyền cứng `streak: 0, done: 0` (`lib/features/home/presentation/home_screen.dart:69`).
- Tab Từ vựng, Ngữ pháp, Tiến độ đang là `ComingSoonScreen`. Flashcard không có tab, mở qua `/home/soon/flashcards` (`lib/app/router.dart`).
- Nút Kết thúc trong chat chỉ dừng giọng đọc rồi quay lại (`ChatScreen._leave`, `ConversationController.end`).
- Worker chỉ có `POST /v1/chat` (`worker/src/index.ts`); cách gọi Gemini có `responseSchema` và `parseReply` kiểm tra kết quả, dùng lại được.
- Chế độ local: mỗi repository có bản local lưu bằng `shared_preferences` (ví dụ `local_profile_repository.dart`).
- Giọng đọc: `TextToSpeechService` + `textToSpeechProvider` nằm trong `features/conversation`. Từ vựng và Flashcard import thẳng từ đó, chưa chuyển sang `core`.

---

## 2. Dữ liệu

### 2.1 Bảng mới trên Supabase

Thêm vào **cuối** `supabase/schema.sql`, chạy lại nhiều lần vẫn an toàn. Tất cả bật RLS, mỗi người chỉ đọc/ghi dòng của mình (`user_id = auth.uid()`), `user_id` mặc định `auth.uid()`.

| Bảng | Cột | Dùng ở |
|---|---|---|
| `activities` | id, user_id, kind (`turn` / `word` / `card` / `quiz`), ref text, created_at | A |
| `conversations` | id, user_id, scenario, turns jsonb, feedback jsonb, created_at | B |
| `user_words` | id, user_id, word, ipa, part_of_speech, definition, example, source (`vocab` / `feedback`), status (`learning` / `known`, mặc định `learning`), review_count int, last_reviewed_at, created_at; **unique (user_id, lower(word))** | B, C, D |
| `quiz_attempts` | id, user_id, score int, total int, answers jsonb (`[{question_id, chosen, correct}]`), created_at | E |

RPC `activity_daily_counts(days int)` → `(day date, count int)`, ngày tính theo `Asia/Ho_Chi_Minh`, chỉ của người gọi (`security invoker`). Dùng cho streak, mục tiêu hôm nay, và lịch 30 ngày của màn Tiến độ sau này.

Index: `activities (user_id, created_at)`, `user_words (user_id, status)`.

### 2.2 Nội dung trong app (`assets/content/`)

- `vocabulary.json`: 20 chủ đề × 20 từ, mỗi chủ đề có `level` (10 beginner, 5 intermediate, 5 advanced). Mỗi từ: `word`, `ipa`, `part_of_speech`, `definition`, `example`. **Toàn bộ tiếng Anh**, không có nghĩa tiếng Việt.
  Chủ đề đề xuất (khớp các tình huống hội thoại): Daily life, School, Food & drinks, Hobbies, Feelings.
- `grammar.json`: 50 câu. Mỗi câu: `id`, `topic` (tiếng Anh), `question` (tiếng Anh, có chỗ trống `___`), `options` (4 lựa chọn tiếng Anh), `answer` (chỉ số), `explanation_vi` (**tiếng Việt**, dưới 30 từ).
  Chủ điểm: present simple/continuous, past simple, articles, prepositions, comparatives, can/must/should, there is/are, countable/uncountable.
- AI soạn nội dung, người dùng duyệt trước khi commit. Có unit test kiểm tra file: đủ trường, `answer` trong khoảng 0–3, không trùng từ/id, `explanation_vi` không rỗng.

### 2.3 Chế độ local

Mỗi repository mới có bản `Local…Repository` lưu JSON bằng `shared_preferences`, cùng interface với bản Supabase. Provider chọn theo `BackendMode` như phần hội thoại. Nội dung (2.2) dùng chung cho cả hai chế độ.

---

## 3. Các bước

Mỗi tính năng một nhánh `feat/<tên>`, mỗi bước một commit.

### A. Hoạt động học + Streak + Mục tiêu ngày (`feat/streak`)

Một hoạt động = 1 lượt nói/gõ trong hội thoại, 1 từ được thêm vào kho, 1 thẻ được ôn, 1 câu quiz được trả lời.

| Bước | Việc | Xong khi |
|---|---|---|
| A1 | Domain `features/activity/`: entity `ActivityKind`, repository `ActivityRepository` (`log(kind, ref)`, `dailyCounts(days)`), hàm thuần `streakFrom(counts, today)` và `doneToday`. | Unit test streak: chuỗi liền nhau, hôm nay chưa học nhưng hôm qua có (vẫn giữ streak), đứt 1 ngày, đổi ngày lúc 0h giờ VN. |
| A2 | SQL `activities` + RPC; `SupabaseActivityRepository`, `LocalActivityRepository`; provider `activitySummaryProvider` (streak, done, goal). | Chạy SQL trên Supabase; ghi một hoạt động thì RPC trả đúng số. |
| A3 | Nối `StreakPill` vào `activitySummaryProvider`. Hội thoại ghi `turn` sau mỗi lượt người học gửi thành công. Ghi lỗi thì bỏ qua, không làm hỏng hội thoại. | Nói 1 câu trong chat, quay về Home thấy `1/10` và streak 1. |

### B. Tổng kết hội thoại (`feat/conversation-feedback`)

| Bước | Việc | Xong khi |
|---|---|---|
| B1 | Worker `POST /v1/feedback`: nhận `{scenario, level, history}` (tối đa 40 lượt, ít nhất 1 lượt `user`, mỗi câu tối đa 500 ký tự), trả `{phrases: [{said, natural}], vocab: [{word, ipa, part_of_speech, definition, example}]}`: 3–5 cách nói tự nhiên hơn, 5–8 từ hay, tất cả tiếng Anh. Dùng `responseSchema`, kiểm tra kết quả như `parseReply`, cùng auth, CORS, mã lỗi như `/v1/chat`. | `npm test` có test cho validate và parse; `curl` lên Worker thật ra đúng JSON. |
| B2 | Domain + data: entity `ConversationFeedback` (mistakes gom từ các lượt + phrases + vocab), `FeedbackRepository` (Worker / Fake), `ConversationHistoryRepository` lưu `conversations` (Supabase / local). | Unit test gom lỗi từ các lượt; Fake trả dữ liệu cố định. |
| B3 | `SavedWordsRepository` + bảng `user_words` (dùng chung cho C, D): `add(word)` (trùng thì bỏ qua), `list(status?)`, `review(id, known)`. Thêm từ thì ghi hoạt động `word`. | Unit test thêm trùng từ không tạo dòng mới. |
| B4 | Màn tổng kết (toàn màn hình, route `/learn/conversation/summary`): lỗi đã mắc (câu sai → câu đúng, giải thích tiếng Việt), cách nói hay, từ vựng có nút đọc và nút "Thêm vào flashcard". Bấm Kết thúc: chưa nói câu nào thì thoát như cũ; có thì mở màn này. Phần lỗi hiện ngay; phần AI có trạng thái đang tải, lỗi thì nút Thử lại. Lưu buổi hội thoại khi có feedback. | Chat 3 câu có lỗi, bấm Kết thúc: thấy đủ 3 phần, thêm 1 từ vào flashcard được; tắt mạng thì vẫn thấy phần lỗi. Widget test màn tổng kết. |

### C. Từ vựng (`feat/vocabulary`)

| Bước | Việc | Xong khi |
|---|---|---|
| C1 | `assets/content/vocabulary.json` + `VocabularyRepository` (đọc asset) + test kiểm tra file. | Test qua; người dùng đã duyệt nội dung. |
| C2 | Tab Từ vựng: danh sách chủ đề → danh sách từ → chi tiết từ (IPA, loại từ, định nghĩa, ví dụ, nút đọc từ và câu ví dụ, nút "Thêm vào flashcard"; từ đã có trong kho thì hiện "Đã thêm"). Route con trong nhánh tab vocabulary. | Chạy web ở chế độ local: đi hết 3 màn, nghe được, thêm từ thì Home tăng 1 hoạt động. |

### D. Flashcard & ôn tập (`feat/flashcards`)

| Bước | Việc | Xong khi |
|---|---|---|
| D1 | Màn Flashcard (thay coming-soon ở `/home/soon/flashcards`, mở từ sao Flashcard): số từ đang học / đã nhớ, nút "Ôn tất cả" và "Ôn từ chưa nhớ". Kho trống thì chỉ dẫn sang Từ vựng. | Mở từ Home ra đúng màn, số liệu đúng. |
| D2 | Phiên ôn: thẻ lật 3D (mặt trước: từ + IPA + nút đọc; mặt sau: định nghĩa + ví dụ), vuốt phải = nhớ, vuốt trái = chưa nhớ, có nút bấm thay vuốt. Mỗi thẻ ghi `review` + hoạt động `card`. Hết phiên hiện số đã nhớ/chưa nhớ. Giảm hiệu ứng: bỏ lật 3D, đổi mặt ngay. | Widget test vuốt/bấm đổi trạng thái; ôn 5 thẻ thì Home tăng 5. |

### E. Quiz ngữ pháp (`feat/grammar-quiz`)

| Bước | Việc | Xong khi |
|---|---|---|
| E1 | `assets/content/grammar.json` + `GrammarRepository` + hàm chọn 10 câu (ưu tiên câu chưa gặp gần đây) + chấm điểm + test kiểm tra file. | Unit test chọn câu và chấm điểm. |
| E2 | Tab Ngữ pháp: màn bắt đầu (điểm lần trước) → 10 câu, chọn đáp án thì hiện đúng/sai ngay, sai thì hiện giải thích tiếng Việt → màn điểm, xem lại câu sai, làm lượt mới. Mỗi câu ghi hoạt động `quiz`; hết lượt lưu `quiz_attempts`. | Làm hết 1 lượt ở chế độ local và Supabase; điểm lần trước hiện đúng. |

---

## 4. Sửa file có sẵn (dự kiến)

- `supabase/schema.sql`: thêm ở cuối (2.1).
- `pubspec.yaml`: khai báo `assets/content/`. **Không cần package mới.**
- `lib/app/router.dart`, `lib/app/routes.dart`: route Từ vựng, Ngữ pháp, Flashcard, màn tổng kết.
- `lib/features/home/presentation/home_screen.dart`: `StreakPill` lấy số thật.
- `lib/features/conversation/presentation/conversation_controller.dart`, `screens/chat_screen.dart`: ghi hoạt động, Kết thúc mở tổng kết.
- `worker/src/index.ts`, `gemini.ts`, `prompt.ts`, `worker.test.ts`: thêm `/v1/feedback`.
- `lib/core/error/failure.dart`: chỉ thêm nếu cần mã lỗi mới.
- `lib/l10n/app_vi.arb`, `app_en.arb`: chuỗi giao diện. Nội dung học không vào `.arb`.

Giao diện các màn mới: theo `docs/design/home-space.md` và `D:\AI-OS\thiet-ke\nguyen-tac-ui.md`, chỉ dùng token đang có, không gradient tím, glow hay emoji làm nhãn. Trước khi code mỗi màn, t mô tả bố cục ngắn để b duyệt.

---

## 5. Tiêu chí nghiệm thu

- [x] Streak và `done/goal` trên Home là số thật, đổi ngày theo giờ VN.
- [x] Mọi loại hoạt động (lượt nói, thêm từ, ôn thẻ, câu quiz) đều được đếm; ghi hoạt động lỗi không làm hỏng màn đang dùng.
- [ ] Kết thúc hội thoại có tổng kết: lỗi (tiếng Việt) khớp với chỗ tô đỏ, cách nói hay và từ vựng (tiếng Anh); thêm từ vào flashcard được; mất mạng vẫn xem được phần lỗi.
- [ ] Từ vựng: 20 chủ đề × 20 từ, lọc theo 3 trình độ, nghe được, thêm vào kho được, không trùng.
- [x] Flashcard: ôn tất cả / ôn từ chưa nhớ, vuốt và bấm đều được, giảm hiệu ứng vẫn dùng được.
- [x] Quiz: 10 câu mỗi lượt, giải thích tiếng Việt khi sai, lưu điểm, hiện điểm lần trước.
- [ ] Chế độ local chạy đủ 5 tính năng (Feedback dùng Fake).
- [ ] Mọi bảng mới bật RLS; `check_secrets` sạch; `flutter analyze` 0 lỗi; `flutter test` và `npm test` qua hết.
- [ ] Thử bằng mắt cả sáng/tối, vi/en, giảm hiệu ứng.

Ngoài phạm vi đợt này: màn Tiến độ (chức năng 6; đã làm ngay sau đợt này, xem bảng đầu file), SRS, sửa/xoá nội dung học trong app.

---

## 6. Nhật ký thay đổi so với plan

| Ngày | Thay đổi | Lý do |
|---|---|---|
| 2026-12-20 | Người dùng đồng ý làm A trước. Một ngày được tính vào streak khi có ít nhất 1 hoạt động (không cần đủ mục tiêu ngày). Chế độ local chỉ lưu số đếm theo ngày, không lưu `kind`/`ref`. | Đơn giản nhất cho streak; màn Tiến độ sau này lấy chi tiết từ Supabase. |
| 2026-12-20 | A có thêm thanh trượt sửa mục tiêu ngày (1–50) trong Hồ sơ; `UpdateProfile` chặn ngoài khoảng, màn Hồ sơ kẹp giá trị cũ về 1–50. | Trước đó app không có chỗ đổi mục tiêu (tester phát hiện), con số mục tiêu gần như vô nghĩa. |
| 2026-12-20 | Streak tự tính lại lúc 0h giờ VN và khi app quay lại từ nền mà đã sang ngày; dữ liệu local đọc lỗi thì làm lại từ đầu. | Lỗi tester bắt trên emulator: để app ở nền qua đêm thì Home vẫn hiện số hôm qua. |
| 2026-12-21 | B1–B2: màn và route tên là `review` (`/learn/conversation/review`). Gọi AI là hàm `review` trong `ConversationRepository`, không tách `FeedbackRepository`. | Worker và bản giả đã có sẵn đường gọi, auth và xử lý lỗi; tách riêng chỉ thêm file. |
| 2026-12-21 | B3: `SavedWordsRepository` mới có `add` và `keys` (từ nào đã lưu). `list`, `review` và quyền sửa trạng thái để tới D. | Chưa màn nào dùng; không mở quyền ghi khi chưa cần. |
| 2026-12-21 | B4: chỉ nút Kết thúc mở tổng kết, mũi tên quay lại vẫn thoát thẳng. Kết thúc cũng đóng mic và bỏ câu trả lời đang chờ. | Trước đó câu trả lời về muộn có thể được đọc đè lên màn sau. |
| 2026-12-21 | Chế độ local giữ 20 buổi nói gần nhất. | `shared_preferences` không hợp để chứa dữ liệu lớn dần. |
| 2026-12-21 | C2: trang con của Từ vựng dùng hiệu ứng mờ 0,28 giây thay vì ngôi sao. | Ngôi sao mất 2 giây mỗi lần, mở 20 từ thì chờ quá lâu. |
| 2026-12-21 | Thêm chọn trình độ trong Hồ sơ (cột `profiles.level`, mặc định `beginner`). Không làm bài kiểm tra đầu vào. | Trước đó app luôn báo với AI là người mới bắt đầu, dù Worker đã hỗ trợ 3 mức. |
| 2026-12-21 | Từ vựng tăng từ 100 lên 400 từ, mức gắn theo chủ đề (không gắn từng từ). Bộ chọn mức trên tab chỉ đổi danh sách đang xem, không đổi trình độ trong Hồ sơ. | Người dùng yêu cầu thêm 100 từ mỗi mức. Gắn theo chủ đề thì màn danh sách từ và chi tiết từ không phải sửa. |
| 2026-12-21 | D: route là `/home/flashcards` và `/home/flashcards/review`, bỏ `/home/soon/...`. `ComingSoonScreen` chỉ còn dùng cho Tiến độ. | Flashcard đã là trang thật. |
| 2026-12-21 | D: từ lâu chưa ôn nhất ra trước. Cột `review_count` có trong bảng nhưng app không ghi. | Đủ để xoay vòng thẻ; đếm lần ôn chưa màn nào dùng. |
| 2026-12-21 | D: hết phiên có trang riêng, liệt kê từ chưa nhớ và nút "Ôn lại n từ chưa nhớ". | Quay thẳng về kho thì không biết vừa quên từ nào. |
| 2026-12-21 | E: lượt mới tránh câu của 3 lượt gần nhất và của lượt vừa xong. | Test bắt được lỗi: bấm "Làm lượt mới" ngay thì câu vừa làm có thể lặp lại. |
| 2026-12-21 | E: điểm lưu ngay khi trả lời câu 10, không đợi mở trang kết quả. | Thoát ở câu cuối vẫn không mất điểm. |
| 2026-12-21 | E: câu hỏi không chia theo trình độ. | Plan không yêu cầu; 50 câu chia 3 mức thì mỗi mức chỉ được một, hai lượt. |
| 2026-12-21 | Viên streak trên Home co cả cụm lại khi thiếu chỗ, không cắt chữ nữa. | Ở 375 px, "2 ngày" bị cắt thành "2 ng…" vì hai ô chữ chia đôi chỗ trống. |
| 2026-12-21 | Tiến độ: làm theo bản vẽ 7.3, không có số thẻ đã nhớ/đang học, điểm quiz gần nhất và số buổi nói như plan cũ. Lịch 35 ngày thay vì 30. | Hai số đầu đã có ở trang Flashcard và Ngữ pháp; 35 ngày thì vừa đúng 5 tuần. |
| 2026-12-21 | Tiến độ: `ActivitySummary` có thêm `lastDays` thay vì thêm provider trả cả bảng đếm. Mất mạng thì `activitySummaryProvider` báo lỗi, không trả về số 0. | Dùng lại đồng hồ 0h và chỗ làm mới sẵn có. Trước đó mất mạng trông như chưa học ngày nào; giờ Home giữ số cũ, Tiến độ hiện thông báo và nút Thử lại. |
| 2026-12-21 | Xoá `coming_soon_screen.dart`, hai chuỗi `comingSoonTitle`, `soonProgress`, và những gì chỉ trang đó dùng: `HorizonMoon`, tham số `backdrop` của `PageShell`. | Cả 5 mục đều đã là trang thật; người dùng đồng ý xoá. |
| 2026-12-22 | Bộ đếm lượt gọi AI là Durable Object, không dùng rate limiting binding của Cloudflare. | Binding đó chỉ đếm gần đúng theo từng vùng và chỉ có chu kỳ 10 hoặc 60 giây, không chặn được theo ngày. Từ bản `78240312`, `wrangler rollback` không lùi về bản cũ hơn được; muốn bỏ giới hạn thì sửa code rồi deploy lại. |
| 2026-12-22 | Hết lượt trong ngày báo riêng "mai nói tiếp nhé", không dùng chung câu "thử lại sau ít giây". | Thử lại sau vài giây không giúp được gì khi đã hết lượt ngày. |
| 2026-12-22 | Gửi mail qua SMTP của Gmail chung, không dùng Brevo hay Resend. | Nhóm chưa có tên miền: Resend không gửi được cho người khác, Brevo thay địa chỉ người gửi. |
| 2026-12-22 | Chat: Uni đứng cạnh mỗi lượt nói của mình như Messenger; mic ra giữa, bỏ đường sóng và sao chỉ lượt nói. "Free talk" thành mục cuối trong danh sách tình huống. Quiz: sao của câu vừa đúng xoay một vòng rồi vào chỗ. | Người dùng khoanh trên màn hình. Độ to của giọng giờ hiện thành vòng đỏ quanh mic, để vẫn biết mic đang nghe thấy. |
| 2026-12-23 | Bỏ màn chọn tình huống và 4 tình huống, chỉ còn Free talk. Tab Trò chuyện và ngôi sao ở Home mở thẳng chat toàn màn hình `/talk`. | Người dùng muốn vào nói ngay. Chat nằm trên các tab nên quay lại về đúng tab cũ, mic không chạy ngầm khi đổi tab. Worker vẫn giữ 4 tình huống cũ, vô hại, dọn khi deploy lần sau. |
| 2026-12-23 | Chủ đề Từ vựng là ngôi sao vàng có icon (`TopicStar`), vàng đậm dâng theo số từ đã lưu; bỏ 20 hình chòm sao. | Dễ giải thích, thêm chủ đề chỉ cần một dòng icon. |
| 2026-12-26 | Trang Chat theo mẫu người dùng gửi: đầu trang có Uni và trạng thái, bong bóng viền tím xanh góc nhọn, ảnh người học bên phải, thanh dưới bàn phím, mic, X. Nền theo sáng/tối của app; cả hai nút X mở tổng kết. | Người dùng chọn. Nhập vai (Roleplay) để sau vì phải sửa prompt và deploy Worker. |
| 2026-12-26 | Các trang học có Uni to, làm mờ ở nền (`UniBackdrop`), chữ phụ đậm lên một chút ở cả app. | Người dùng khoanh 5 trang và yêu cầu nền phải mờ; trang con cùng mục cũng có để chuyển trang không bị mất nền. |
| 2026-12-26 | Uni ở nền nhỏ lại (70% xuống 55% chiều cao màn hình) và xoay theo từng đợt như meme OIIA. | Người dùng yêu cầu. Xoay có nghỉ và dưới 3 vòng mỗi giây để vẫn đọc bài được. |
