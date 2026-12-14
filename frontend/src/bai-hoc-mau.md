# Git cơ bản
Học các lệnh Git dùng hằng ngày.

## Bài: Commit đầu tiên
Git lưu lại từng phiên bản của mã nguồn. Mỗi lần lưu gọi là một **commit**.

- `git init` tạo kho mới
- `git add .` chọn file sẽ lưu
- `git commit -m "lời nhắn"` lưu lại

### Bài tập
Tạo thư mục `thu-git`, thêm file `ghi-chu.txt` rồi commit.

### Đáp án
Chạy lần lượt: `git init`, `git add .`, `git commit -m "commit dau tien"`.

## Bài: Nhánh
Nhánh giúp làm một tính năng mà không ảnh hưởng nhánh chính.

`git switch -c tinh-nang` tạo nhánh mới và chuyển sang đó.

## Test
### Lệnh nào tạo một commit?
- [x] git commit
- [ ] git add
- [ ] git init
> `git add` mới chỉ chọn file, `git commit` mới lưu.

### Lệnh nào tạo nhánh mới và chuyển sang đó?
- [ ] git branch -d
- [x] git switch -c
- [ ] git log
