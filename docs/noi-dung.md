# Định dạng nội dung

Sửa file xong thì khởi động lại backend (hoặc `docker compose restart app`).

    content/<chủ-đề>/topic.md
    content/<chủ-đề>/week-01/week.md
    content/<chủ-đề>/week-01/day-001.md
    content/<chủ-đề>/week-01/quiz.md
    content/<chủ-đề>/week-04/big-exam.md      (mỗi 4 tuần)
    content/<chủ-đề>/week-26/final-exam.md    (tuần cuối)

## topic.md

    ---
    title: AWS chuyên sâu
    description: Mô tả ngắn
    order: 2
    status: ready        (soon = hiện "Sắp mở")
    ---

## week.md
Phần đầu gồm `week`, `title`, `focus`.

## day-NNN.md

    ---
    day: 1
    title: Tên bài
    goal: Mục tiêu
    output: Sản phẩm cần nộp
    ---

    <!-- theory -->
    Lý thuyết (Markdown)

    <!-- exercise -->
    Đề bài

    <!-- answer -->
    Đáp án

Bài lab SQL đặt cạnh file ngày, phải có đủ cặp đề và đáp án:
`day-001.notebook.task.sql` / `.answer.sql`, `day-001.big.task.sql` / `.answer.sql`.

## quiz.md

    ---
    title: Test tuần 1
    ---

    ## Câu hỏi?
    - [x] Đáp án đúng (đúng một dòng được đánh dấu)
    - [ ] Sai
    - [ ] Sai
    - [ ] Sai
    > Giải thích

Vị trí đáp án được xáo khi ra đề.

## Thêm chủ đề mới
Tạo thư mục mới trong `content/` theo cấu trúc trên, đánh số tuần liên tục từ 1 và số ngày không trùng nhau.
