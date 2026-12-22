# AiLanguage

Ứng dụng học tiếng Anh cho trẻ em và bạn trẻ, có linh vật **Uni** (quả địa cầu biết xoay). Flutter + Riverpod + go_router + Supabase.

## Chạy thử

```powershell
flutter pub get
flutter run
```

Lần build Android đầu tiên, Gradle tự tải ~135 MB model giọng nói và nhận dạng giọng (Supertonic, Moonshine, Silero VAD) vào `android/app/src/main/assets/models/` (không vào git), kiểm sha256 rồi gói vào APK. Các lần sau không tải lại.

Khi chưa nối Supabase, app tự chạy ở **chế độ trên máy**: tài khoản và ảnh đại diện lưu ngay trên thiết bị (mật khẩu chỉ lưu dạng hash có salt). Quên mật khẩu và mã xác nhận email cần Supabase. Vào Cài đặt → "Lưu dữ liệu" để biết app đang dùng chế độ nào.

## Nối Supabase (gói Free)

1. Tạo project trên [supabase.com](https://supabase.com/dashboard).
2. Vào **SQL Editor**, dán toàn bộ [`supabase/schema.sql`](supabase/schema.sql) rồi bấm Run. File này tạo bảng `profiles`, luật bảo mật (RLS) và bucket ảnh `avatars` riêng tư.
3. Vào **Authentication → Sign In / Providers → Email**: đặt *Minimum password length* là **8** (khớp với app). Chưa nối mail thì tắt *Confirm email* để đăng ký vào thẳng; nối rồi thì bật lại, xem [Gửi mail thật](#gửi-mail-thật-quên-mật-khẩu-xác-nhận-email).
4. Vào **Project Settings → API Keys**, chép **Project URL** và **Publishable key**.
5. Tạo file `env/supabase.json` (đã nằm trong `.gitignore`) theo mẫu `env/supabase.example.json`:
   ```json
   {
     "SUPABASE_URL": "https://xxxx.supabase.co",
     "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_..."
   }
   ```
6. Chạy app kèm cấu hình:
   ```powershell
   flutter run --dart-define-from-file=env/supabase.json
   ```

### Về bảo mật

- **Publishable key** là khóa công khai, được thiết kế để nằm trong app. Dữ liệu được bảo vệ bằng Row Level Security: mỗi người chỉ đọc/sửa được hồ sơ và ảnh của chính mình.
- **Secret key / service_role key** tuyệt đối không đưa vào app hay vào git. Các key AI (Gemini) chỉ nằm trong Cloudflare Worker Secrets (xem phần Nói chuyện với Uni).

### Giới hạn gói Free cần biết

- 50.000 người dùng/tháng, database 500 MB, lưu file 1 GB, băng thông 5 GB/tháng.
- Project **tự tạm dừng sau 1 tuần không có hoạt động**. Khi đó vào dashboard bấm *Restore*.
- Email mặc định của Supabase chỉ gửi được vài thư mỗi giờ và không cho sửa mẫu thư, nên phải nối SMTP riêng (phần dưới).

### Gửi mail thật (quên mật khẩu, xác nhận email)

Cần tài khoản Supabase có quyền sửa cài đặt đăng nhập (chủ project có sẵn); thiếu quyền thì các ô chỉ đọc được.

Nhóm chưa có tên miền riêng nên dùng **SMTP của một Gmail chung** (500 thư/ngày, miễn phí). Resend cần tên miền mới gửi được cho người khác; Brevo đổi địa chỉ người gửi `@gmail.com` thành một địa chỉ lạ của họ. Dùng Gmail lập riêng cho app, đừng dùng Gmail cá nhân: ai có mật khẩu ứng dụng là đọc được hộp thư đó.

1. Trên Gmail chung: bật **Xác minh 2 bước**, rồi tạo **mật khẩu ứng dụng** ở <https://myaccount.google.com/apppasswords>. Chỉ dán nó vào ô ở bước 2, không lưu vào file, chat hay git.
2. Supabase → **Authentication → Emails → SMTP Settings**, bật *Custom SMTP*: Host `smtp.gmail.com`, Port `587`, Username và Sender email là địa chỉ Gmail chung, Sender name `AiLanguage`, Password là mật khẩu ứng dụng viết liền không dấu cách.
3. **Authentication → Emails → Templates**, sửa 2 mẫu để gửi **mã số** thay vì link (app nhập mã ngay trong app):
   - *Confirm signup*: `Mã xác nhận của bạn: {{ .Token }}`
   - *Reset password*: `Mã đặt lại mật khẩu: {{ .Token }}`
4. Trong app, thử **Quên mật khẩu** với một tài khoản của mình. Nhận được mã và đổi được mật khẩu thì mới sang bước 5.
5. **Authentication → Sign In / Providers → Email**: bật *Confirm email*. Bật trước khi mail chạy thì không ai đăng ký được nữa.

## Nói chuyện với Uni (tab Talk)

Chọn tình huống → chat kiểu Messenger: Uni đọc to câu hỏi (Web Speech API), bấm mic để nói (MoonshineJS chạy ngay trong trình duyệt, miễn phí), lỗi sai hiện chữ đỏ, chạm vào để xem cách sửa và giải thích tiếng Việt. Mic bị chặn thì gõ phím thay.

- **Không có Worker** (mặc định): Uni dùng vài luật ngữ pháp cố định để demo, không cần key nào.
- **Có AI thật (Gemini)**: chạy Cloudflare Worker trong `worker/`. Key Gemini **chỉ** nằm trong Worker, không bao giờ trong app.

### Chạy Worker trên máy

1. Lấy key miễn phí ở [Google AI Studio](https://aistudio.google.com/apikey).
2. Chép `worker/.dev.vars.example` thành `worker/.dev.vars` (đã nằm trong `.gitignore`) rồi **tự dán key** vào dòng `GEMINI_API_KEY=`.
   `DEV_SKIP_AUTH=1` trong file đó cho phép chạy khi chưa có Supabase; nó chỉ có tác dụng trên `localhost`.
3. Chạy Worker:
   ```powershell
   cd worker
   npm install
   npm run dev
   ```
4. Thêm `"AI_WORKER_URL": "http://127.0.0.1:8787"` vào `env/supabase.json` (xem mẫu `env/supabase.example.json`), hoặc khi chưa có Supabase:
   ```powershell
   flutter run -d chrome --web-port 5181 --dart-define=AI_WORKER_URL=http://127.0.0.1:8787
   ```
   Cổng của trang web phải nằm trong `ALLOWED_ORIGINS` ở `worker/wrangler.toml`.

Kiểm tra Worker: `npm test` (giới hạn đầu vào, CORS, 401) và `npm run typecheck`.

### Đưa Worker lên Cloudflare (gói Free)

```powershell
cd worker
npx wrangler login
npx wrangler secret put GEMINI_API_KEY
npx wrangler deploy
```

Worker của nhóm đã chạy ở `https://ai-language-worker.ailanguage-app.workers.dev`, nối với project Supabase trong `worker/wrangler.toml`. Để dùng nó, `env/supabase.json` cần thêm `"AI_WORKER_URL": "https://ai-language-worker.ailanguage-app.workers.dev"`, rồi chạy app trên cổng 5181:

```powershell
flutter run -d chrome --web-port 5181 --dart-define-from-file=env/supabase.json
```

Deploy lại (người có quyền vào tài khoản Cloudflare của nhóm). Lúc `wrangler login`, ở trang cấp quyền phải tick tài khoản của nhóm, không thì `deploy`/`tail` báo Authentication error. Log lỗi của Worker xem ở Cloudflare dashboard > ai-language-worker > Observability.

```powershell
cd worker
npx wrangler login
npx wrangler deploy
npx wrangler secret put GEMINI_API_KEY
npx wrangler secret put SUPABASE_PUBLISHABLE_KEY
```

Mỗi tài khoản được gọi AI tối đa 15 lần/phút và 100 lần/ngày (tính theo giờ Việt Nam), chung cho chat và tổng kết. Đổi hai số này ở đầu `worker/src/limiter.ts` rồi deploy lại. Bộ đếm là Durable Object, có trong gói Free.

Hai secret chỉ cần đặt một lần, deploy lại không mất. Khi có địa chỉ web thật, thêm nó vào `ALLOWED_ORIGINS` trong `worker/wrangler.toml`. **Không** đặt `DEV_SKIP_AUTH` trên Worker thật.

## Cấu trúc

```
lib/
  app/        app.dart, router.dart, routes.dart
  core/       theme, motion (chuyển trang giọt nước), widgets (Uni, nút, icon), error, result, usecase, di, config
  features/
    auth/       domain → data (Supabase | Local) → presentation (đăng ký, đăng nhập, mã email, quên mật khẩu)
    profile/    hồ sơ (bảng profiles) và ảnh đại diện (bucket avatars)
    settings/   giao diện sáng/tối, ngôn ngữ vi/en, hiệu ứng giọt nước
    home/       trang chủ, mục tiêu hôm nay
  l10n/       app_vi.arb, app_en.arb
supabase/     schema.sql
env/          supabase.example.json (bản thật supabase.json không đưa lên git)
```
