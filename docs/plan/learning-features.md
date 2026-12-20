# Plan: Feedback, Streak, Từ vựng, Flashcard, Quiz

> Viết ngày 2026-12-20, tiếp nối `docs/plan/ai-conversation.md` (mục 7, chức năng 1–5). Phần Hội thoại AI đã xong.
> Luật làm việc giữ nguyên như mục 0 của file đó: hỏi trước mỗi bước, mỗi bước một commit nhỏ, `check_secrets` sạch, `flutter analyze` + `flutter test` (và `npm test` trong `worker/` nếu đụng tới) sau mỗi bước, liệt kê file tạo/sửa/xoá.

---

## Tiến độ (checkpoint 2026-12-20)

Q1–Q6 ở mục 0 đã được duyệt theo đề xuất. Nhánh `feat/streak`, **chưa push**.

| Tính năng | Trạng thái | Ghi chú |
|---|---|---|
| A. Hoạt động học + Streak + Mục tiêu ngày | **Xong** | Commit `4761eeb` (plan) và `a5182ca` (tính năng). SQL `activities` + RPC đã chạy trên Supabase nhóm. tester-senior test 2 vòng trên emulator Android: đạt. `flutter analyze` sạch, 90/90 test. |
| B. Tổng kết hội thoại | Chưa bắt đầu | Phải deploy lại Worker (tài khoản Cloudflare của Minh, người dùng đã được mời). |
| C. Từ vựng | Chưa bắt đầu | |
| D. Flashcard | Chưa bắt đầu | |
| E. Quiz ngữ pháp | Chưa bắt đầu | |

Ngoài plan, cùng nhánh: `039c103` header chat hiện "Practice mode: no AI" khi app build không có `AI_WORKER_URL`.

**Còn tồn sau A (không chặn):**
- Mới ghi hoạt động `turn`. `word`/`card`/`quiz` sẽ được ghi khi làm C, D, E.
- Chế độ Supabase chưa thử đầu-cuối trong app; mới chạy SQL, kiểm tra quyền/RLS và đối chiếu tên tham số với code. Lần đầu chạy app với `env/supabase.json` nên chat 1 câu rồi xem viên streak.
- Viên streak cắt chữ khi số ngày rất lớn (`365 ng…`).
- Thanh trượt mục tiêu có 49 vạch chia, trông hơi dày.
- Chưa nghe TalkBack thật; mới kiểm cây accessibility.
- Có từ trước: hàng chọn màu Uni trong Hồ sơ tràn 8px ở màn ~320dp.

**Việc tiếp theo:** push `feat/streak`, mở PR vào `main` (merge thì hỏi Minh trước), rồi bắt đầu B1.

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

- `vocabulary.json`: 5 chủ đề × 20 từ. Mỗi từ: `word`, `ipa`, `part_of_speech`, `definition`, `example`. **Toàn bộ tiếng Anh**, không có nghĩa tiếng Việt.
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
- [ ] Mọi loại hoạt động (lượt nói, thêm từ, ôn thẻ, câu quiz) đều được đếm; ghi hoạt động lỗi không làm hỏng màn đang dùng. (Lượt nói và ghi lỗi: xong ở A. Còn thêm từ, ôn thẻ, câu quiz.)
- [ ] Kết thúc hội thoại có tổng kết: lỗi (tiếng Việt) khớp với chỗ tô đỏ, cách nói hay và từ vựng (tiếng Anh); thêm từ vào flashcard được; mất mạng vẫn xem được phần lỗi.
- [ ] Từ vựng: 5 chủ đề × 20 từ, nghe được, thêm vào kho được, không trùng.
- [ ] Flashcard: ôn tất cả / ôn từ chưa nhớ, vuốt và bấm đều được, giảm hiệu ứng vẫn dùng được.
- [ ] Quiz: 10 câu mỗi lượt, giải thích tiếng Việt khi sai, lưu điểm, hiện điểm lần trước.
- [ ] Chế độ local chạy đủ 5 tính năng (Feedback dùng Fake).
- [ ] Mọi bảng mới bật RLS; `check_secrets` sạch; `flutter analyze` 0 lỗi; `flutter test` và `npm test` qua hết.
- [ ] Thử bằng mắt cả sáng/tối, vi/en, giảm hiệu ứng.

Ngoài phạm vi đợt này: màn Tiến độ (chức năng 6; dữ liệu A, D, E đã đủ để làm), SRS, sửa/xoá nội dung học trong app.

---

## 6. Nhật ký thay đổi so với plan

| Ngày | Thay đổi | Lý do |
|---|---|---|
| 2026-12-20 | Người dùng đồng ý làm A trước. Một ngày được tính vào streak khi có ít nhất 1 hoạt động (không cần đủ mục tiêu ngày). Chế độ local chỉ lưu số đếm theo ngày, không lưu `kind`/`ref`. | Đơn giản nhất cho streak; màn Tiến độ sau này lấy chi tiết từ Supabase. |
| 2026-12-20 | A có thêm thanh trượt sửa mục tiêu ngày (1–50) trong Hồ sơ; `UpdateProfile` chặn ngoài khoảng, màn Hồ sơ kẹp giá trị cũ về 1–50. | Trước đó app không có chỗ đổi mục tiêu (tester phát hiện), con số mục tiêu gần như vô nghĩa. |
| 2026-12-20 | Streak tự tính lại lúc 0h giờ VN và khi app quay lại từ nền mà đã sang ngày; dữ liệu local đọc lỗi thì làm lại từ đầu. | Lỗi tester bắt trên emulator: để app ở nền qua đêm thì Home vẫn hiện số hôm qua. |
