---
title: Test lớn 1 (tuần 1–4): Database và API
---

<!-- exercise -->
Thiết kế chức năng **nộp đơn nhận nuôi** của CatHub:
1. DDL cho `cats`, `users`, `applications` có đủ PK, FK, CHECK.
2. Ràng buộc: một người không có hai đơn `pending` cho cùng một mèo.
3. Query lấy 20 đơn mới nhất của một mèo, kèm index phù hợp.
4. Endpoint tạo đơn: method, URL, request, các status code.

<!-- answer -->
```sql
CREATE TABLE users (id bigint generated always as identity primary key, email text not null unique);
CREATE TABLE cats (id bigint generated always as identity primary key, name text not null,
  status text not null check (status in ('available','adopted')));
CREATE TABLE applications (id bigint generated always as identity primary key,
  cat_id bigint not null references cats(id), user_id bigint not null references users(id),
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now());
CREATE UNIQUE INDEX one_pending ON applications (cat_id, user_id) WHERE status = 'pending';
CREATE INDEX applications_cat_recent ON applications (cat_id, created_at DESC);
SELECT id, user_id, status, created_at FROM applications
WHERE cat_id = 1 ORDER BY created_at DESC LIMIT 20;
```
Endpoint: `POST /api/cats/{id}/applications`. Trả 201 kèm Location; 400 dữ liệu sai; 401 chưa đăng nhập; 404 không có mèo; 409 đã có đơn pending hoặc mèo không còn available.
