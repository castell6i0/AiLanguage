# Plan: Hội thoại với AI (ưu tiên số 1) + các chức năng làm tiếp

> Người nhận: **LeThienMinh** (và AI agent Minh dùng).
> Viết ngày 2026-12-17. Chủ dự án vắng, **Minh là người quyết định** trong lúc làm. File này là **đề xuất đã chuẩn bị sẵn**: AI dùng nó làm phương án mặc định, nhưng vẫn phải hỏi Minh như dưới đây.
> Đọc trước: `CLAUDE.md` (quy tắc làm việc với AI, bảo mật, đội subagent), `README.md` (cách chạy, nối Supabase).

---

## 0. Luật cho người/AI làm việc này

**AI luôn hỏi Minh trước khi làm.** Mỗi bước ở mục 5: AI trình bày sẽ làm gì, đụng file nào, phương án đề xuất (lấy từ file này), rồi **chờ Minh đồng ý** mới làm. Minh muốn đổi gì so với file này thì theo Minh, và ghi lại thay đổi vào cuối file (mục 8).

**Phải hỏi riêng, kể cả khi Minh đã đồng ý cả bước:**
- Xoá hoặc ghi đè một file đã có.
- Đổi bảng/RLS đã có trong `supabase/schema.sql`.
- Cài package mới không có trong file này.
- Commit, push, merge. AI không tự làm. Merge vào `main` thì Minh hỏi chủ dự án trước.

**Luôn luôn:**
- Làm trên nhánh `feat/ai-conversation`, commit nhỏ theo từng bước (Bước 1, 2, 3…).
- Sau mỗi lần sửa code và trước mỗi commit: `sh tool/check_secrets.sh` phải ra `clean`.
- Key Gemini **chỉ** nằm trong Cloudflare Worker Secrets. Không có trong `lib/`, `web/`, `android/`, `ios/`, `assets/` hay git.
- Chạy `flutter analyze` và `flutter test` sau mỗi bước, báo kết quả thật.
- Hết mỗi bước, liệt kê các file đã tạo / sửa / xoá.
- Giữ kiến trúc sẵn có: `domain → data → presentation`, `Result<T>` / `Failure` trong `lib/core`, Riverpod provider, chuỗi giao diện qua `lib/l10n/app_vi.arb` + `app_en.arb` (không viết cứng tiếng Việt/Anh trong widget).
- **Ngôn ngữ (đây là app học tiếng Anh):**
  - **Tiếng Anh:** toàn bộ nội dung học. Gồm lời AI (câu chào, trả lời, "So you mean…"), tên tình huống, từ vựng và định nghĩa, ví dụ, flashcard, câu hỏi và đáp án quiz, gợi ý cách nói tự nhiên.
  - **Tiếng Việt:** chỉ phần **giải thích chỗ sai**. Gồm ô giải thích khi chạm từ đỏ, phần lỗi trong tổng kết cuối buổi, giải thích khi chọn sai đáp án quiz.
  - Giao diện app (nút, menu, thông báo lỗi, cài đặt) vẫn đổi vi/en theo Cài đặt qua l10n. Nội dung học **không** đưa vào file `.arb`.
- Tôn trọng cài đặt giảm hiệu ứng (`lib/core/motion/motion_scope.dart`).

---

## 1. Hiện trạng (để khỏi đi tìm)

- Flutter, **chạy web trước**. Riverpod 3, go_router 18, Supabase (auth, `profiles`, bucket `avatars`, có RLS).
- Có chế độ `BackendMode.local` khi chưa nối Supabase (`lib/core/config/backend_mode.dart`).
- Thanh tab dưới có tab **Hội thoại** (`HomeTab.conversation`, route `/learn/conversation`), hiện đang là `ComingSoonScreen`.
- Chưa có backend AI (chưa có Cloudflare Worker).

---

## 2. Trải nghiệm cần có (đúng ý chủ dự án)

Giao diện giống một khung chat nhắn tin: bong bóng AI bên trái (avatar Uni), bong bóng của mình bên phải. **Nút mic tròn to ở giữa, dưới cùng**, có hiệu ứng.

**Luân phiên (turn-based), không bao giờ nói chồng:**

1. **AI nói trước**: Uni chào và hỏi một câu theo tình huống đã chọn. Bong bóng hiện ra, đồng thời AI đọc to (TTS). Lúc này mic **bị khoá** (mờ, Uni có hiệu ứng "đang nói").
2. **Đến lượt mình**: mic sáng lên và "thở" nhẹ để báo đến lượt.
3. **Bấm mic để nói**: mic đổi màu, có các vòng sóng lan ra theo **độ to giọng thật**. Bấm lần nữa để dừng (hoặc tự dừng khi im lặng khoảng 1,5 s).
4. **Chuyển giọng thành chữ** (STT): bong bóng của mình hiện câu vừa nói.
5. **AI bắt lỗi ngay trong bong bóng của mình**: các từ sai được **tô đỏ** (chữ đỏ + gạch chân lượn sóng). Chạm vào từ đỏ thì hiện ô nhỏ: từ đúng + giải thích ngắn bằng tiếng Việt.
6. **AI nói lại câu chuẩn**: bong bóng AI mở đầu bằng *"So you mean: '…'?"*, phần đã sửa tô **xanh lá đậm**, rồi nói tiếp câu trả lời và một câu hỏi để mình nói tiếp. AI đọc to cả hai phần.
   - Câu không có lỗi thì bỏ phần "So you mean", AI chỉ trả lời bình thường.
7. Quay lại bước 2. Có nút **Kết thúc** ở góc trên phải.

**Có sẵn đường lui:** cạnh mic có nút bàn phím nhỏ để gõ chữ thay vì nói (khi trình duyệt chặn mic, STT lỗi, hoặc để dễ dùng hơn).

### Trạng thái của mic (một enum duy nhất)

| Trạng thái | Mic trông thế nào | Bấm mic |
|---|---|---|
| `aiSpeaking` | mờ, khoá; Uni có hiệu ứng nói | không làm gì |
| `waitingUser` | màu chính, "thở" nhẹ (scale 1.0 ↔ 1.06, 1,6 s) | bắt đầu ghi |
| `listening` | đỏ/hồng, 2–3 vòng sóng lan ra, độ lớn theo âm lượng mic | dừng ghi |
| `transcribing` / `thinking` | vòng tròn quay quanh mic, khoá | không làm gì |
| `error` | màu thường + thông báo nhỏ phía trên + nút Thử lại | thử lại |

Khi bật giảm hiệu ứng: bỏ thở và vòng sóng, chỉ đổi màu và icon.

---

## 3. Quyết định kỹ thuật (đã chốt)

| Hạng mục | Chọn | Ghi chú |
|---|---|---|
| STT trên web | **MoonshineJS** (`@moonshine-ai/moonshine-js`, model `tiny`), chạy trong trình duyệt, miễn phí | Còn beta: **ghim version** (xem bản mới nhất trên npm lúc làm, tham khảo 0.1.29). Lần đầu tải model thì hiện "Đang chuẩn bị mic…". |
| STT trên Android (sau) | `sherpa_onnx` + model Moonshine | Không làm trong đợt này, nhưng interface phải cho phép thay vào. |
| TTS (đợt này) | **Web Speech API** `speechSynthesis`, giọng `en-US` | Miễn phí, có sẵn trên trình duyệt. **Soprano-TTS** để sau, làm thành bước thử riêng (mục 7). |
| AI | **Google Gemini API, free tier**, model Flash | Tra tên model Flash miễn phí mới nhất trên ai.google.dev lúc làm, không đoán. |
| Backend giữ key | **Cloudflare Worker (gói Free)**, thư mục `worker/` ở gốc repo, TypeScript, `wrangler` | Key Gemini: `wrangler secret put GEMINI_API_KEY`. |
| Xác thực gọi Worker | App gửi `Authorization: Bearer <Supabase access token>`. Worker kiểm tra bằng `GET {SUPABASE_URL}/auth/v1/user` (kèm header `apikey` = publishable key). Hợp lệ mới gọi Gemini. | Chạy được với mọi kiểu khoá JWT của Supabase, không cần JWT secret. |
| Chế độ `local` (chưa có Supabase) | Dùng `FakeConversationRepository`: trả lời giả, bắt lỗi giả theo vài luật cứng | Để làm UI và test được mà không cần mạng hay key. |
| Lưu lịch sử | Đợt này **chỉ giữ trong bộ nhớ**. Lưu vào Supabase ở chức năng làm tiếp số 1 (Feedback). | |
| Vị trí màn chat | (2026-12-23: bỏ màn chọn, tab mở thẳng chat Free talk, xem `docs/design/learning-pages.md` 6.1.) Tab Hội thoại = **màn chọn tình huống**. Bấm một tình huống thì mở màn chat **toàn màn hình** (`parentNavigatorKey: root`, che thanh tab), để mic ở giữa đáy không đụng thanh tab. | |

### Hợp đồng API Worker

`POST {AI_WORKER_URL}/v1/chat`

Request:
```json
{
  "scenario": "ordering_coffee",
  "level": "beginner",
  "history": [
    { "role": "ai", "text": "Hi! What would you like to drink?" },
    { "role": "user", "text": "I wants a hot chocolate" }
  ]
}
```
- Lượt cuối của `history` luôn là `user`. Worker chỉ bắt lỗi **lượt cuối**.
- Worker giới hạn: tối đa 20 lượt gần nhất, mỗi câu tối đa 500 ký tự, `scenario` phải nằm trong danh sách cho phép. Sai thì trả `400`.

Response `200` (Gemini trả đúng JSON này qua `responseMimeType: application/json` + `responseSchema`):
```json
{
  "corrections": [
    { "wrong": "wants", "fix": "want", "note_vi": "Chủ ngữ I đi với động từ nguyên mẫu: I want." }
  ],
  "corrected": "I want a hot chocolate.",
  "recast": "So you mean: \"I want a hot chocolate\"?",
  "reply": "Great choice! Would you like whipped cream on top?"
}
```
- Không có lỗi thì `corrections: []`, `recast: null`.
- Lỗi: `401` (token sai hoặc hết hạn), `429` (hết quota Gemini, app báo "Uni hơi mệt, thử lại sau ít giây"), `502` (Gemini lỗi).
- CORS: chỉ cho origin trong biến `ALLOWED_ORIGINS` (localhost lúc dev + domain thật sau này).

**Lời nhắc hệ thống (system prompt), ý chính:** Bạn là Uni, gia sư tiếng Anh thân thiện cho học sinh Việt Nam. Theo đúng tình huống `{scenario}` và trình độ `{level}`. `reply` tối đa 2 câu ngắn và luôn kết thúc bằng một câu hỏi để người học nói tiếp. Chỉ bắt lỗi thật (ngữ pháp, chọn từ, từ vựng) trong câu cuối của người học. **Bỏ qua** viết hoa, dấu câu và lỗi chính tả do máy nghe nhầm. `wrong` phải là chuỗi **nguyên văn** có trong câu người học. `note_vi` viết tiếng Việt, ngắn hơn 20 từ.

**Tô đỏ ở app:** không tin vị trí (offset) do AI trả về. App tự tìm từng `wrong` trong câu người học: không phân biệt hoa thường, tìm từ vị trí sau lỗi trước, khớp theo ranh giới từ. Không tìm thấy thì bỏ qua lỗi đó, không crash.

Lượt mở đầu của AI **không gọi Gemini**: lấy câu chào soạn sẵn theo tình huống (nhanh, tiết kiệm quota).

---

## 4. Cấu trúc file cần tạo

```
worker/                                   # Cloudflare Worker (TypeScript)
  src/index.ts                            # route /v1/chat, CORS, validate input
  src/auth.ts                             # verifySupabaseUser(token)
  src/gemini.ts                           # gọi Gemini + responseSchema
  src/prompt.ts                           # system prompt + danh sách scenario
  wrangler.toml                           # vars: SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, ALLOWED_ORIGINS (không có secret)
  package.json, tsconfig.json
  .dev.vars.example                       # mẫu; .dev.vars thật bị gitignore

lib/features/conversation/
  domain/
    entities/scenario.dart                # id, tiêu đề tiếng Anh, câu chào mở đầu tiếng Anh, icon
    entities/chat_turn.dart               # sealed ChatTurn: AiTurn(text, recast?, fixedWords) | UserTurn(text, corrections)
    entities/correction.dart              # wrong, fix, noteVi
    entities/tutor_reply.dart             # corrections, corrected, recast?, reply
    repositories/conversation_repository.dart   # abstract: Future<Result<TutorReply>> reply(Scenario, List<ChatTurn>)
    services/speech_to_text_service.dart  # abstract: Future<void> start(); Future<String> stop(); Stream<double> level; Future<void> warmUp()
    services/text_to_speech_service.dart  # abstract: Future<void> speak(String); Future<void> stop()
    usecases/send_user_turn.dart
  data/
    worker_conversation_repository.dart   # http POST tới Worker, kèm Supabase access token
    fake_conversation_repository.dart     # cho BackendMode.local và test
    tutor_reply_mapper.dart               # JSON ↔ entity
    stt/moonshine_web_stt.dart            # dart:js_interop gọi window.aiLanguageStt
    stt/unsupported_stt.dart              # nền tảng chưa hỗ trợ: báo lỗi, app chuyển sang gõ chữ
    tts/web_speech_tts.dart
  presentation/
    conversation_providers.dart           # chọn impl theo BackendMode + nền tảng
    conversation_controller.dart          # Notifier: danh sách lượt + MicPhase
    mic_phase.dart                        # enum ở mục 2
    screens/scenario_picker_screen.dart   # nội dung tab Hội thoại
    screens/chat_screen.dart
    widgets/chat_bubble.dart
    widgets/corrected_text.dart           # RichText tô đỏ + ô giải thích khi chạm
    widgets/recast_text.dart              # "So you mean…" với phần sửa tô xanh
    widgets/mic_button.dart               # hiệu ứng theo MicPhase
    widgets/text_input_fallback.dart

web/moonshine_bridge.js                   # nạp MoonshineJS (version ghim), mở window.aiLanguageStt = { warmUp, start, stop, onLevel }
```

**Sửa file có sẵn** (chỉ những chỗ này):
- `web/index.html`: thêm `<script type="module" src="moonshine_bridge.js">`.
- `lib/app/router.dart` + `lib/app/routes.dart`: tab Hội thoại trỏ sang `ScenarioPickerScreen`, thêm route `/learn/conversation/chat/:scenario` (toàn màn hình).
- `lib/core/error/failure.dart`: thêm `AiFailure` (với code: `quota`, `unauthorized`, `badResponse`) và `SpeechFailure` (`micDenied`, `unsupported`, `modelLoad`).
- `lib/l10n/app_vi.arb`, `app_en.arb`: chuỗi mới.
- `env/supabase.example.json`: thêm `"AI_WORKER_URL": "http://127.0.0.1:8787"`. URL Worker không phải bí mật.
- `pubspec.yaml`: thêm `http` (và `web` nếu cần cho interop).
- `.gitignore`: thêm `worker/.dev.vars`, `worker/node_modules/`, `worker/.wrangler/`.
- `tool/check_secrets.sh`: thêm `*.dev.vars` vào danh sách file bị chặn (trừ `*.example`).

**Danh sách tình huống ban đầu** (5 cái, tên hiện trên app bằng tiếng Anh): `self_intro` (Introduce yourself), `ordering_coffee` (Order a drink), `school_day` (A day at school), `hobbies` (Hobbies), `free_talk` (Free talk).

---

## 5. Các bước làm (theo thứ tự, mỗi bước một commit)

| Bước | Việc | Xong khi |
|---|---|---|
| **1** | Domain + `FakeConversationRepository` + `ConversationController` + `MicPhase`. Unit test chuyển trạng thái. | `flutter test` qua: AI nói → chờ → nghe → nghĩ → AI nói. |
| **2** | UI chat: bong bóng, `CorrectedText` (tô đỏ + ô giải thích), `RecastText`, `MicButton` (đủ hiệu ứng), ô gõ chữ dự phòng, màn chọn tình huống, route. Chạy với Fake + gõ chữ. | Chạy `flutter run -d chrome` ở chế độ local, chat bằng gõ chữ được, từ sai đỏ, có "So you mean". Có widget test cho `CorrectedText` (gồm trường hợp không tìm thấy `wrong`). |
| **3** | TTS: `WebSpeechTts`. AI đọc to; mic khoá trong lúc đọc, đọc xong thì mở. | Nghe được giọng, không nói chồng. |
| **4** | STT: `moonshine_bridge.js` + `MoonshineWebStt` + mức âm lượng cho vòng sóng. Xử lý trường hợp bị từ chối quyền mic: chuyển sang gõ chữ. | Nói vào mic thì ra chữ trong bong bóng; vòng sóng nhảy theo giọng. |
| **5** | Worker: `/v1/chat`, auth Supabase, Gemini + schema, CORS, giới hạn input, mã lỗi. Chạy `wrangler dev` với `.dev.vars`. | `curl` không có token thì `401`; có token thật thì ra đúng JSON mẫu. |
| **6** | `WorkerConversationRepository` + nối provider theo `BackendMode`. Xử lý `401`/`429`/`502` thành thông báo thân thiện (l10n). | Chat thật với Gemini qua Worker, key không xuất hiện ở đâu trong app. |
| **7** | Hoàn thiện: kiểm tra giao diện sáng/tối, giảm hiệu ứng, cả vi/en; `flutter analyze` sạch; `check_secrets` sạch; cập nhật `README.md` (cách chạy Worker). | Đủ mục 6. |

---

## 6. Tiêu chí nghiệm thu (checklist)

- [x] Luân phiên đúng: không bao giờ ghi âm khi AI đang đọc.
- [x] Từ sai trong câu của mình bị tô đỏ; chạm vào thì thấy từ đúng + giải thích tiếng Việt.
- [x] Câu có lỗi thì AI nói *"So you mean: …?"*, phần sửa tô xanh, và đọc to.
- [x] Câu không lỗi thì không có "So you mean".
- [x] Mic ở giữa đáy, có đủ hiệu ứng 5 trạng thái; giảm hiệu ứng vẫn dùng được (giảm hiệu ứng: kiểm bằng code, chưa thử bằng mắt).
- [x] Chặn mic hoặc STT lỗi thì vẫn chat được bằng gõ chữ.
- [x] Chế độ local (không Supabase, không Worker) vẫn chạy được với Fake.
- [x] `grep` cả repo không thấy key Gemini; `sh tool/check_secrets.sh` ra `clean`.
- [x] `flutter analyze` 0 lỗi, `flutter test` qua hết.

### Việc người thật phải làm (AI không làm thay) — xong 2026-12-18
- Tạo tài khoản **Cloudflare** (Free) và chạy `npx wrangler login`.
- Lấy **Gemini API key** ở Google AI Studio, rồi tự gõ `npx wrangler secret put GEMINI_API_KEY` (và tự điền `worker/.dev.vars` khi chạy ở máy).
- Deploy: `npx wrangler deploy`, rồi điền URL Worker vào `env/supabase.json`.

---

## 7. Chức năng làm tiếp (nếu còn thời gian/token)

> Chức năng 1–5 đã được lên plan chi tiết ở `docs/plan/learning-features.md` (thứ tự mới: Streak trước). Tiến độ xem mục "Tiến độ" đầu file đó. Chức năng 8 (Android) đã xong ở các commit 2026-12-19.

Danh sách và thứ tự đã chuẩn bị sẵn để AI khỏi phải hỏi "làm gì tiếp". **Trước khi bắt đầu mỗi chức năng, AI vẫn trình bày kế hoạch ngắn và chờ Minh đồng ý.**

Mỗi chức năng: nhánh riêng `feat/<tên>`, cùng luật ở mục 0, bảng mới đều **bật RLS** (mỗi người chỉ đọc/ghi dữ liệu của mình; bảng nội dung chung chỉ cho `authenticated` đọc). SQL thêm vào **cuối** `supabase/schema.sql`, viết kiểu chạy lại nhiều lần vẫn an toàn (`if not exists`, `drop policy if exists`).

1. **AI Conversation Feedback**: bấm Kết thúc thì Worker có thêm `POST /v1/feedback`, trả về: danh sách lỗi đã mắc (câu sai, câu đúng, giải thích **tiếng Việt**), 3–5 cách nói tự nhiên hơn (tiếng Anh), 5–8 từ vựng hay (từ, IPA, định nghĩa tiếng Anh, ví dụ tiếng Anh). Màn tổng kết có nút "Thêm vào flashcard" cho từng từ. Bảng `conversations` (user_id, scenario, turns jsonb, feedback jsonb, created_at).
2. **Hoạt động học + Streak + Mục tiêu ngày**: bảng `activities` (user_id, kind, ref, created_at). Mỗi lượt nói xong, mỗi từ đã học, mỗi thẻ đã ôn, mỗi câu quiz là 1 hoạt động. Mục tiêu dùng `profiles.daily_goal` (mặc định 10, đã có). Streak tính bằng hàm SQL theo múi giờ `Asia/Ho_Chi_Minh`. Nối vào `StreakPill` có sẵn ở Home. Tạo service `ActivityLogger` dùng chung.
3. **Vocabulary Learning**: bảng `topics` (tên tiếng Anh), `words` (word, ipa, part_of_speech, definition, example, topic_id; tất cả tiếng Anh, không có nghĩa tiếng Việt), seed 5 chủ đề × 20 từ. Màn danh sách chủ đề → danh sách từ → chi tiết, có nút đọc (dùng lại `TextToSpeechService`).
4. **Flashcard & Review**: bảng `user_words` (user_id, word_id, status: `learning`/`known`, last_reviewed_at, review_count). Thẻ lật 3D, vuốt phải là đã nhớ, vuốt trái là chưa nhớ. Có chế độ "Ôn lại từ chưa nhớ". Từ thêm từ Feedback (mục 1) cũng vào đây.
5. **Grammar Quiz**: bảng `grammar_questions` (seed 50 câu; câu hỏi, 4 lựa chọn và chủ điểm bằng tiếng Anh; giải thích đáp án bằng **tiếng Việt**), `quiz_attempts`. Mỗi lượt 10 câu; trả lời xong hiện đúng/sai + giải thích; cuối lượt hiện điểm.
6. **Learning Progress**: màn Tiến độ: số từ đã nhớ/đang học, điểm quiz gần nhất, số buổi hội thoại, lịch streak 30 ngày, tiến độ mục tiêu hôm nay.
7. **Thử Soprano-TTS** (bước thử, không đưa vào app nếu không đạt): thử chạy Soprano-80M; đo RAM, độ trễ câu đầu và chất lượng giọng. Nếu đạt thì thêm `SopranoTts` sau `TextToSpeechService`. Nếu không thì ghi kết quả vào `docs/` và giữ Web Speech (hoặc thử Kokoro-82M).
8. **Android**: `sherpa_onnx` + Moonshine cho STT, `flutter_tts` hoặc Kokoro cho TTS, theo đúng interface đã có.

Thiết kế giao diện cho các mục 3–6: đọc `docs/design/home-space.md` và giữ phong cách Uni/vũ trụ đang có; không dùng gradient tím, glow hay emoji làm nhãn.

---

## 8. Nhật ký thay đổi so với plan (Minh quyết)

| Ngày | Thay đổi | Lý do |
|---|---|---|
| 2026-12-18 | Worker có `DEV_SKIP_AUTH=1` (chỉ trong `worker/.dev.vars`, chỉ có tác dụng khi Worker chạy trên localhost) để bỏ qua kiểm tra token Supabase. | Chưa có project Supabase; vẫn thử được AI thật với key Gemini. Worker deploy thật vẫn bắt buộc token. |
| 2026-12-18 | App ở chế độ trên máy dùng Worker khi có `AI_WORKER_URL` (không gửi token); không có thì dùng `FakeConversationRepository` (vài luật ngữ pháp cố định). | Chạy và demo được không cần key nào. |
| 2026-12-18 | Model mặc định `gemini-3.5-flash-lite` (biến `GEMINI_MODEL` trong `wrangler.toml`); Worker bỏ cuộc sau 20 s. | Ngày 2026-12-18 `gemini-3.8-flash` quá tải (trên 40 s hoặc 503), bản Flash-Lite ổn định trả lời trong khoảng 3 s, có free tier. Đổi model không cần sửa code. |
| 2026-12-18 | Màn hội thoại làm theo kiểu Messenger: bong bóng trái/phải, avatar Uni, ô "Write a message…". Câu nhắc lại (recast) là một bong bóng riêng, trước câu trả lời. | Theo hình mẫu chủ dự án gửi. |
| 2026-12-18 | Ngoài web: `UnsupportedStt` (app chuyển sang gõ phím) và `SilentTts`. | MoonshineJS và Web Speech chỉ có trên web; Android/iOS để giai đoạn sau. |
| 2026-12-18 | Gộp `tutor_reply_mapper.dart` vào `worker_conversation_repository.dart` (hàm `parseTutorReply`). | Chỉ vài dòng, một nơi dùng. |
| 2026-12-18 | Supabase thật: project `AiLanguage` (Free, Asia-Pacific), đã chạy `supabase/schema.sql`. Tắt *Confirm email*: đăng ký vào thẳng. | Supabase giờ chỉ cho sửa mẫu email (gửi mã số) khi đã có SMTP riêng. Quên mật khẩu cần SMTP, xem README mục "Gửi mail thật". |
| 2026-12-18 | Worker đã deploy: `https://ai-language-worker.ailanguage-app.workers.dev`. `SUPABASE_PUBLISHABLE_KEY` là Worker secret, không nằm trong `wrangler.toml`. | `check_secrets` chặn chuỗi có dạng key; giữ nguyên luật đó thay vì nới ra. |
| 2026-12-18 | Chạm vào chữ đỏ mở popup bằng `GestureDetector` + `ensureTooltipVisible`. | Tooltip tự mở khi chạm không ăn với chuột trên web. |
| 2026-12-19 | Android có mic và giọng đọc (mục 7.8): `SherpaMoonshineStt` (gói `sherpa_onnx`, Moonshine v2 tiny English quantized) và `NativeTts` (`flutter_tts`, giọng en-US của máy). Thay `SilentTts` (đã xoá). | Lần đầu mở tab Talk, app tải 3 file model (~44 MB) từ Hugging Face, kiểm sha256 rồi lưu vào máy, không cần gói giải nén. Model nạp ở isolate riêng, mic bật ngay không chờ model. |
| 2026-12-19 | Màn chọn tình huống tải trước model nghe và khởi động giọng đọc. Giọng đọc có hạn chờ theo độ dài câu. | Vào chat là nói được ngay; engine TTS treo cũng không khoá mic. |
| 2026-12-19 | Lượt ghi âm không có đoạn nào đủ to thì coi là rỗng, không đưa vào model. | Moonshine bịa ra chữ "You" từ im lặng (đã thấy trên emulator). |
| 2026-12-19 | Mic Android dùng Silero VAD (sherpa-onnx, 0,6 MB) thay cho ngưỡng âm lượng: chỉ đoạn có giọng người mới vào Moonshine, im 1,5 s thì tự dừng. Không nghe ra giọng thì báo "Uni didn't catch that" (`SpeechError.notHeard`) và giữ mic. | Ngưỡng cố định bỏ sót người nói nhỏ (đo được 0.1487 dưới ngưỡng 0.15) và để lọt tiếng ồn. |
| 2026-12-19 | Giọng Uni trên Android: Supertonic int8 (sherpa-onnx, ~96 MB tải lần đầu, kiểm sha256, chạy trong isolate riêng, phát qua AudioTrack trong `MainActivity.kt`). Tách câu: câu đầu phát trong lúc câu sau đang tạo. Chưa tải xong hoặc lỗi thì dùng `NativeTts`. Web ưu tiên giọng "Natural" của Edge. | Đã thử Kokoro v1.0: trên PC mất 2,9 s cho 1,4 s giọng và bỏ từ không có trong từ điển ("Uni", "What's"). Supertonic mất 0,4 s cho 2,9 s và đọc đủ chữ. Model theo giấy phép OpenRAIL-M (miễn phí). |
| 2026-12-19 | Tải model bằng `modelFiles` dùng chung: ghi thẳng xuống đĩa và tính sha256 theo từng khúc. | Không giữ cả file 40 MB trong RAM. |
| 2026-12-19 | Cài đặt có mục "Giọng Uni" (chỉ hiện trên Android): Nam = Supertonic giọng 9 (mặc định), Nữ = giọng 4. Lưu ở `settings.voice`, đổi là có hiệu lực từ câu Uni nói kế tiếp. | Người dùng nghe 10 giọng mẫu và chọn 4, 9. Đo cao độ: giọng 0–4 là nữ, 5–9 là nam. |
| 2026-12-19 | Gói sẵn model vào APK (Supertonic, Moonshine, Silero VAD, ~106 MB nén): Gradle task `fetchModels` tải và kiểm sha256 lúc build vào `android/app/src/main/assets/models/` (gitignore). Lần đầu mở app, `MainActivity` chép model ra bộ nhớ máy (kênh `ailanguage/models`). Bỏ code tải model trong app và gói `path_provider`. Giọng Uni nạp ngay khi mở app; nếu chưa xong thì Uni chờ tối đa 8 s, không đổi sang giọng máy giữa chừng. | Người dùng muốn mở app là có giọng ngay, không phải tải. Đo trên emulator (release, tắt mạng): màn đầu hiện sau 4,7 s, vào hội thoại ngay thì Uni nói bằng Supertonic sau ~2 s. APK release 243 MB (đủ 3 ABI). |
| 2026-12-19 | Sửa theo review của tester: bấm dừng lúc model mic còn đang nạp không còn làm mic kẹt (`stop` chờ `start` xong); giọng Uni lỗi giữa chừng thì giọng máy chỉ đọc phần chưa nói; `stop` không xếp thêm câu vào worker; thread AudioTrack bắt lỗi, không làm sập app; Gradle tải model có timeout. Còn lại: Moonshine giải mã trên UI isolate (câu dài làm UI khựng), chưa chuyển sang isolate riêng như ghi ở dòng 2026-12-19 đầu tiên. | Giữ luật không kẹt mic và hội thoại liền mạch. |
| 2026-12-19 | Moonshine giải mã trong worker isolate riêng (giống Supertonic): UI isolate chỉ giữ VAD, gửi âm thanh bằng `TransferableTypedData`, nhận lại chữ. | Câu dài không còn làm UI khựng. Đo trên PC: 12,5 s âm thanh giải mã 374 ms, UI vẫn chạy đủ 23/23 nhịp 16 ms. VAD ở lại UI isolate vì mỗi khúc chỉ vài ms. |
| 2026-12-19 | Worker chạy gần vùng Google ở Mỹ (`[placement] region = "gcp:us-central1"` trong `worker/wrangler.toml`) và bật Logs (`[observability.logs]`), đã deploy lại. App in mã lỗi khi Worker không trả 200. | Gemini trả 400 "User location is not supported" khi Cloudflare chạy Worker ở trạm Hong Kong (người dùng ở VN), app báo "Uni got confused". Sau khi sửa, thử trên emulator: Uni bắt lỗi "I is" → "I am". |
| 2026-12-19 | Giọng Uni to hơn và hết rè trên Android: mỗi câu Supertonic được nâng tới đỉnh 0,9 (tối đa x8); AudioTrack buffer 0,5 s, ghi kiểu chờ, luồng ưu tiên âm thanh. Giọng Nữ đổi từ 4 sang 1. | Supertonic phát ra chỉ khoảng -28 dBFS; buffer cũ 91 ms câu nào cũng underrun (sau khi sửa: 0). Đo trên PC bằng Moonshine (10 câu x 6 lần): giọng 4 sai/mất 10,7/84 chữ, giọng 1 chỉ 6,8; tăng numSteps không giúp. Người dùng nghe 10 giọng và chọn Nam 9, Nữ 1. Rè/mất chữ còn lại trên emulator là do emulator (WAV tạo trên PC nghe sạch). |
