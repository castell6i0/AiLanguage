# AiLanguage

Ứng dụng học tiếng Anh cho trẻ em và bạn trẻ, có linh vật **Uni** (quả địa cầu biết xoay). Flutter + Riverpod + go_router + Supabase.

## Chạy thử

```powershell
flutter pub get
flutter run
```

Khi chưa nối Supabase, app tự chạy ở **chế độ trên máy**: tài khoản và ảnh đại diện lưu ngay trên thiết bị (mật khẩu chỉ lưu dạng hash có salt). Quên mật khẩu và mã xác nhận email cần Supabase. Vào Cài đặt → "Lưu dữ liệu" để biết app đang dùng chế độ nào.

## Nối Supabase (gói Free)

1. Tạo project trên [supabase.com](https://supabase.com/dashboard).
2. Vào **SQL Editor**, dán toàn bộ [`supabase/schema.sql`](supabase/schema.sql) rồi bấm Run. File này tạo bảng `profiles`, luật bảo mật (RLS) và bucket ảnh `avatars` riêng tư.
3. Vào **Authentication → Email Templates**, sửa 2 mẫu để gửi **mã số** thay vì link (app nhập mã ngay trong app):
   - *Confirm signup*: thêm dòng `Mã xác nhận của bạn: {{ .Token }}`
   - *Reset password*: thêm dòng `Mã đặt lại mật khẩu: {{ .Token }}`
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
- **Secret key / service_role key** tuyệt đối không đưa vào app hay vào git. Các key AI (Gemini) sẽ chỉ nằm trong Cloudflare Worker Secrets ở Giai đoạn 7.

### Giới hạn gói Free cần biết

- 50.000 người dùng/tháng, database 500 MB, lưu file 1 GB, băng thông 5 GB/tháng.
- Project **tự tạm dừng sau 1 tuần không có hoạt động**. Khi đó vào dashboard bấm *Restore*.
- Email mặc định của Supabase chỉ gửi được vài thư mỗi giờ. Trước khi phát hành, nối SMTP miễn phí (ví dụ Brevo hoặc Resend) ở **Authentication → SMTP Settings**. Khi đang phát triển có thể tắt *Confirm email* ở **Authentication → Sign In / Providers → Email** để đăng ký vào thẳng.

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
