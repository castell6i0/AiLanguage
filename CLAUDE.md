# AiLanguage – quy tắc làm việc

- Chia giai đoạn, dùng OOP (Clean Architecture: domain → data → presentation).
- Hỏi trước khi làm; người dùng là người quyết định.
- Khi sửa/xoá phải liệt kê đủ các file đã tạo, sửa, xoá.
- Mọi dịch vụ phải miễn phí.

## Bảo mật (luôn kiểm tra)

- Tuyệt đối không đưa mật khẩu, secret key, `service_role` key, API key AI hay token vào frontend (`lib/`, `web/`, `android/`, `ios/`, `assets/`) hay vào git.
- Chỉ publishable key của Supabase được nằm trong app, và chỉ qua `--dart-define-from-file=env/supabase.json` (file này bị `.gitignore`). Dữ liệu được bảo vệ bằng RLS.
- Key AI (Gemini…) chỉ nằm ở backend (Cloudflare Worker Secrets).
- Trước mỗi commit và sau mỗi lần sửa code: chạy `sh tool/check_secrets.sh`. Hook `.githooks/pre-commit` tự chạy nó (bật bằng `git config core.hooksPath .githooks`).
