# Định dạng nội dung

## Cách nhanh: một file .md là một chủ đề

Trang **Bài học** có nút **Tải file mẫu** và ô gõ trực tiếp.

    # Tên chủ đề
    Một dòng mô tả

    ## Bài: Tên bài
    Lý thuyết
    ### Bài tập
    Đề bài
    ### Đáp án
    Đáp án
    ### Trắc nghiệm
    #### Câu hỏi?
    - [x] Đúng
    - [ ] Sai
    > Giải thích

    ## Test
    ### Câu hỏi?
    - [x] Đúng
    - [ ] Sai
    > Giải thích

Bài tập, đáp án, trắc nghiệm, test đều không bắt buộc. Mỗi phần Test kết thúc một tuần; không có Test thì cứ 7 bài thành một tuần. Upload lại file cùng tên chủ đề sẽ thay toàn bộ nội dung cũ, giữ tiến độ theo số thứ tự bài.

Chỉ quản trị viên thêm, sửa, xóa và tải file bài học.

## Cách đầy đủ: nhiều file

Bài học nằm trong database. Thêm hoặc sửa bằng trang **Bài học**, có hiệu lực ngay, không cần khởi động lại. Sửa file trong `content/` trên máy **không** làm đổi bài đã nạp: hãy upload lại.

Upload được:
- một file `.zip` chứa thư mục chủ đề (tên thư mục là mã chủ đề: chữ thường không dấu, số, gạch ngang);
- hoặc các file `.md`, `.sql` lẻ vào một chủ đề đã chọn. File có tên trùng nhau giữa các tuần (`week.md`, `quiz.md`) thì phải dùng zip.

Upload chỉ thêm và ghi đè file, không xóa file cũ. Muốn bỏ một file thì tải chủ đề về, xóa chủ đề, rồi upload lại bản đã bỏ file. Cả chủ đề được kiểm tra trước khi lưu; sai một chỗ thì không lưu gì. Giới hạn: 20 MB mỗi lần gửi, 30 MB sau khi giải nén.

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

    <!-- quiz -->
    ## Câu hỏi?
    - [x] Đúng
    - [ ] Sai
    > Giải thích

Phần `quiz` không bắt buộc, viết như `quiz.md` bên dưới. Học viên làm nó ngay dưới bài học và được chấm điểm. Các câu này cũng vào kho câu của tuần, nên xuất hiện cả trong test tuần, test lớn, thi thử và ôn tập; đừng chép lại câu đã có trong `quiz.md`.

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

Giữa câu hỏi và các đáp án có thể thêm Markdown tùy ý: đoạn code, bảng số liệu, mô tả tình huống. Chữ giữa hai dấu `` ` `` trong câu hỏi, đáp án, giải thích hiện thành code, giữa hai cặp `**` hiện in đậm. Vì đáp án bị xáo, đừng viết "đáp án đầu", "hai câu sau" trong lời giải thích.

    ## Đoạn code này in ra gì?

    ```csharp
    Console.WriteLine(1 + 1);
    ```

    - [x] `2`
    - [ ] `11`
    > Cộng hai số nguyên.

Test tuần lấy 20 câu, test lớn 50, test cuối khóa 60 (ít hơn nếu kho chưa đủ câu).

Vị trí đáp án được xáo khi ra đề. Không để đáp án trống. Lịch sử thi và lịch ôn gắn với **nội dung** câu hỏi, nên thêm, bớt hay đổi chỗ câu đều an toàn; sửa chữ trong câu (kể cả phần thêm) thì app coi là câu mới, kết quả cũ của câu đó không còn tính.

## Thêm chủ đề mới
Tạo thư mục theo cấu trúc trên, nén thành zip rồi upload; đánh số tuần liên tục từ 1 và số ngày không trùng nhau.
