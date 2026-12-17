---
name: review-commit
description: Review thay đổi trong repo hiện tại, sửa lỗi rõ ràng, rồi viết commit message. Dùng khi b nói "review rồi commit", "viết commit cho t", "check code trước khi commit".
---

# Review và commit

1. `git status` và `git diff` (cả staged và chưa staged). Không có thay đổi thì báo và dừng.
2. Kiểm tra **trước tiên là secret**: API key, mật khẩu, token, chuỗi kết nối, file `.env`, `appsettings.*.json` có giá trị thật. Thấy thì dừng lại báo b, không commit.
3. Review theo thứ tự: lỗi logic/crash → bảo mật (injection, thiếu kiểm tra quyền, dữ liệu người dùng) → xử lý lỗi → hiệu năng rõ ràng → đặt tên/thừa code. Chỉ nêu vấn đề thật, kèm `file:dòng`.
4. Chạy build, lint và test của dự án (xem `CLAUDE.md` của dự án). Báo kết quả thật.
5. Lỗi nhỏ, chắc chắn thì đề xuất sửa luôn; lỗi lớn hoặc cần quyết định thì hỏi b.
6. Viết commit message theo Conventional Commits (`feat:`, `fix:`, `refactor:`, `docs:`, `test:`, `chore:`), dòng đầu dưới 72 ký tự, thân giải thích *tại sao*. Theo ngôn ngữ commit cũ của repo (`git log --oneline -10`).
7. Hỏi b trước khi `git commit`. Không bao giờ tự `git push` khi b chưa bảo. Không dùng `--no-verify`.
