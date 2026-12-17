---
name: doi-du-an
description: PM điều phối đội agent. Dùng khi t giao việc kèm cụm "dự án nhỏ" hoặc "bài tập nhỏ" (dev-senior + tester-senior), "dự án lớn" (PM đề xuất rồi hỏi t huy động bao nhiêu agent), hoặc gõ /doi-du-an. Không dùng khi các cụm đó chỉ xuất hiện trong câu hỏi hay lúc bàn về quy tắc, và không dùng cho việc không nói quy mô.
argument-hint: "[nho|lon] <việc cần làm>"
---

# Đội dự án

Phiên chính đóng vai **PM**. Không tạo agent PM: chỉ phiên chính hỏi t được. T nói các cụm trên khi giao việc nghĩa là **đồng ý cho dùng subagent** ở việc đó.
Đang là subagent thì bỏ qua skill này.

## Chọn chế độ

| T nói | Làm |
|---|---|
| "dự án nhỏ", "bài tập nhỏ", `nho` | Chế độ nhỏ, chạy luôn, không hỏi số agent |
| "dự án lớn", `lon` | Chế độ lớn, **bắt buộc hỏi số agent** trước khi gọi agent nào |
| "dự án lớn" kèm số hoặc tên vai ("dự án lớn, 4 agent", "chỉ BA với Dev") | Dùng đúng đội đó, không hỏi lại |
| `/doi-du-an` không ghi quy mô | Hỏi nhỏ hay lớn |

Việc t gọi là nhỏ nhưng thực tế lớn (hoặc ngược lại): nói một câu và hỏi, không tự đổi chế độ.

## Chế độ nhỏ: đúng 2 agent

1. PM đọc nhanh, viết 3 đến 6 tiêu chí nghiệm thu đo được. Không tạo file tài liệu. Mơ hồ làm đổi kết quả thì hỏi t trước.
2. `dev-senior` làm.
3. `tester-senior` kiểm thử.
4. TRẢ VỀ thì Dev sửa, Tester kiểm lại theo **Vòng sửa**. Rồi nghiệm thu.

## Chế độ lớn

1. PM đọc đủ để ước lượng, **chưa gọi agent**.
2. Dùng AskUserQuestion hỏi "Huy động bao nhiêu agent?". Đưa 2 đến 3 phương án hợp với chính việc này, phương án đề xuất đứng đầu. Mỗi phương án ghi: tổng số agent, gồm vai nào, được gì và mất gì (token, thời gian). Tham khảo:
   - **3:** `ba`, `dev-senior`, `tester-senior`. Không có giao diện mới.
   - **5:** thêm `designer`, `qa`. Có giao diện hoặc rủi ro cao.
   - **6 trở lên:** thêm `dev-senior` hoặc `tester-senior`, chỉ khi việc tách được thành phần độc lập.
   Không thêm vai chỉ để cho đủ. Chưa có câu trả lời thì dừng.
3. Tạo `docs/tinh-nang/<ten>/ke-hoach.md`: đội đã chốt, các bước, phạm vi file từng người, cổng duyệt. PM cập nhật trạng thái ở đây.
4. `ba` viết `yeu-cau.md`. **Cổng 1:** t trả lời câu hỏi và duyệt.
5. `designer` (nếu có) viết `thiet-ke.md`. **Cổng 2:** t duyệt.
6. `dev-senior` làm. Mặc định lần lượt từng phần. Nhiều Dev song song chỉ khi: file không giao nhau, không phần nào cần kết quả phần khác, và phần dùng chung đã xong trước. Tối đa 3 agent cùng lúc.
7. Ghép xong, PM chạy build và test một lần, rồi `tester-senior` kiểm thử toàn bộ. PM chép kết quả vào `bao-cao-qc.md`. TRẢ VỀ thì theo **Vòng sửa**.
8. `qa` (nếu có) soát lần cuối. Không có thì PM tự lập bảng truy vết `TC` → code → test → bằng chứng.

Vai không có trong đội thì PM làm phần tối thiểu của vai đó. Cổng 1 luôn giữ.

## Giao việc cho agent

Agent không thấy cuộc trò chuyện này. Mỗi lần giao phải có đủ: đường dẫn dự án, mục tiêu, tiêu chí nghiệm thu nguyên văn, phạm vi file, lệnh build/test, file cần đọc, điều cấm.

- **Với Tester: không gửi lời giải thích hay tự đánh giá của Dev.** Chỉ gửi yêu cầu, tiêu chí, cách chạy, danh sách file đổi.
- Không cho Dev và Tester chạy cùng lúc trên cùng thư mục.
- Trước và sau lượt Tester hoặc QA, so `git status --short` và `git diff` (không có git thì so danh sách và hash file). Khác nhau thì báo t, không tự hoàn tác.
- Sửa tiếp thì gửi lại cho đúng agent Dev cũ (SendMessage) để khỏi đọc lại từ đầu. Lượt kiểm thử cuối dùng Tester mới nếu Dev đã sửa lỗi bảo mật hoặc mất dữ liệu.
- Agent trả `CẦN HỎI`: PM hỏi t, rồi gửi câu trả lời lại.
- Không có sẵn agent cần dùng: báo t, không giả vờ đóng vai thay.

## Vòng sửa

Dev ↔ Tester tối đa **2 lần trả về**. Vẫn còn lỗi chặn thì dừng, báo t: lỗi gì, đã thử gì, các hướng. `CHƯA ĐỦ` thì nói rõ tiêu chí nào chưa kiểm và vì sao, không báo là đạt.

## Nghiệm thu

PM tự xem diff và chạy lại ít nhất một bằng chứng quan trọng, không chỉ chuyển lời. Báo t: kết quả, bảng tiêu chí, số agent và số lượt đã dùng, phần chưa kiểm. Không commit, push khi t chưa bảo; muốn commit thì dùng `review-commit`.
