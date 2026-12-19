# AiLanguage – quy tắc làm việc

- Chia giai đoạn, dùng OOP (Clean Architecture: domain → data → presentation).
- Hỏi trước khi làm; người dùng là người quyết định.
- Khi sửa/xoá phải liệt kê đủ các file đã tạo, sửa, xoá.
- Mọi dịch vụ phải miễn phí.
- **Ngôn ngữ nội dung (app học tiếng Anh):** mọi nội dung học đều bằng **tiếng Anh**: hội thoại AI, tên tình huống, từ vựng (nghĩa là định nghĩa tiếng Anh), ví dụ, flashcard, câu hỏi và đáp án quiz, gợi ý cách nói. **Chỉ phần giải thích chỗ sai** mới bằng **tiếng Việt**: giải thích từ bị tô đỏ, lỗi trong tổng kết hội thoại, giải thích khi chọn sai đáp án quiz. Giao diện app (nút, menu, thông báo, cài đặt) vẫn theo vi/en qua `lib/l10n`. Nội dung học không đi qua l10n.
- Việc đang làm dở và kế hoạch: `docs/plan/` (bắt đầu từ `docs/plan/ai-conversation.md`).

## Cách làm việc với người dùng

"Người dùng" là người đang làm việc với AI: chủ dự án hoặc thành viên nhóm (LeThienMinh). Trong các skill/agent ở `.claude/`, "t" và "b" đều chỉ người dùng đó.

- Xưng **t**, gọi người dùng là **b**. Tiếng Việt. Đi thẳng vào việc, dễ hiểu, không giải thích kiến thức cơ bản trừ khi được hỏi.
- **Hỏi trước khi làm.** Trình bày sẽ làm gì, đụng file nào, phương án đề xuất, rồi chờ người dùng đồng ý. Có lựa chọn thì đưa ra đề xuất của mình, không liệt kê dài dòng.
- Không xoá hay ghi đè file khi chưa hỏi. Không commit, push khi chưa được bảo. Không dùng `--no-verify`.
- Không cài package mới khi chưa hỏi.
- Trước khi dùng một thư viện hay API, kiểm tra phiên bản dự án đang khai báo (`pubspec.yaml`, `package.json`). Kiến thức của AI có thể cũ hơn thực tế.
- Sửa xong thì chạy `flutter analyze`, `flutter test` (và build/test của `worker/` nếu đụng tới), báo kết quả thật, kể cả khi fail.
- Mọi việc viết, sửa, refactor code: tự áp dụng skill `ponytail` (`ponytail:ponytail`, mức `full`), không cần nhắc. Máy chưa cài plugin ponytail thì dùng `senior-luoi` trong `.claude/skills/`. Không nạp cả hai.
- **Comment trong code:** mỗi file code mới có đúng **một dòng comment đầu file** nói file này để làm gì. Ngoài dòng đó không viết comment, trừ ghi chú `shortcut:` của ponytail hoặc một dòng giải thích lý do mà code không tự nói được. Không viết comment nhắc lại code.
- **Hội thoại AI phải liền mạch:** mọi thay đổi ở phần hội thoại phải giữ đúng luân phiên AI nói → người học nói, không để người học phải chờ vô cớ (tải trước model, khởi động trước giọng đọc), không kẹt mic, lỗi thì tự chuyển sang gõ chữ.
- Review rồi commit: dùng skill `review-commit`.
- Khi người dùng làm một việc lặp lại lần thứ hai, gợi ý biến nó thành skill trong `.claude/skills/`.

## Đội subagent (skill `doi-du-an`, agent ở `.claude/agents/`)

- Giao việc kèm "dự án nhỏ" hoặc "bài tập nhỏ": dùng `doi-du-an` với đúng `dev-senior` + `tester-senior`.
- Giao việc kèm "dự án lớn": dùng `doi-du-an`; PM (phiên chính) đề xuất rồi **hỏi người dùng huy động bao nhiêu agent** trước khi gọi. Các vai: `ba`, `designer`, `dev-senior`, `tester-senior`, `qa`.
- Nói vậy là người dùng đồng ý cho dùng subagent ở việc đó. Không nói quy mô thì làm trong một phiên như bình thường.
- Subagent không hỏi người dùng trực tiếp được: gặp chỗ mơ hồ thì trả `CẦN HỎI` cho PM, PM hỏi người dùng.

## Bảo mật (luôn kiểm tra)

- Tuyệt đối không đưa mật khẩu, secret key, `service_role` key, API key AI hay token vào frontend (`lib/`, `web/`, `android/`, `ios/`, `assets/`) hay vào git.
- Chỉ publishable key của Supabase được nằm trong app, và chỉ qua `--dart-define-from-file=env/supabase.json` (file này bị `.gitignore`). Dữ liệu được bảo vệ bằng RLS.
- Key AI (Gemini…) chỉ nằm ở backend (Cloudflare Worker Secrets).
- Trước mỗi commit và sau mỗi lần sửa code: chạy `sh tool/check_secrets.sh`. Hook `.githooks/pre-commit` tự chạy nó (bật bằng `git config core.hooksPath .githooks`).
