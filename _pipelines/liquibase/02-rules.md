# Liquibase Rules

## 1) Naming và tổ chức file

- Mỗi ticket tạo 1 file riêng: `liquibase/change-log/<ticket>.yaml`
- Không gộp nhiều ticket business không liên quan vào cùng 1 file.

## 2) ChangeSet identity

- `changeSet.id` phải unique toàn bộ repository.
- Convention khuyến nghị: `<ticket>-001`, `<ticket>-002`, ...

## 3) Tính bất biến migration

- Không chỉnh sửa nội dung changeSet đã apply ở môi trường shared/production.
- Nếu cần thay đổi, tạo changeSet mới.

## 4) Rollback

Bắt buộc khai báo `rollback` khi:

- drop table/column
- data migration khó đảo ngược
- thay đổi có rủi ro cao

## 5) SQL safety

- Tránh `SELECT *` trong migration data fix.
- DDL phải rõ ràng kiểu dữ liệu và constraint.
- Ưu tiên idempotent check khi cần (`preConditions`).

## 6) Master changelog

- Mọi file changeSet mới phải được include trong `liquibase/changelog-master.yaml`.
- Không xóa include cũ trừ khi có quyết định kiến trúc và migration reset.

## 7) Mapping với `.specify`

- Nội dung migration phải trace được tới yêu cầu trong `.specify` (user story, acceptance criteria, domain rule).
- Trong `comment` nên ghi ngắn nguồn thay đổi, ví dụ: `from .specify/ticket-123`.
