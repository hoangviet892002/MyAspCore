---
description: Chạy pipeline Liquibase và tạo/cập nhật changeSet từ .specify + _pipelines/liquibase
---

## User Input

```text
$ARGUMENTS
```

Bạn phải dùng nội dung user nhập sau `/liquibase.pipeline` làm tham số đầu vào.

## Mục tiêu

1. Chạy script `scripts/run-liquibase-pipeline.sh` để:
   - tạo file `liquibase/change-log/<ticket>.yaml`
   - cập nhật `liquibase/changelog-master.yaml`
2. Đọc rule/step tại:
   - `_pipelines/liquibase/01-steps.md`
   - `_pipelines/liquibase/02-rules.md`
   - `_pipelines/liquibase/03-agent-prompt-template.md`
3. Hoàn thiện nội dung changeSet YAML đúng chuẩn Liquibase.

## Cú pháp khuyến nghị

Người dùng nên gọi theo format:

`/liquibase.pipeline --ticket ticket-123 --author hoangviet --title "create users table" --spec .specify/requirements/ticket-123.md`

Nếu user không truyền đủ `--ticket` thì yêu cầu user bổ sung.

## Quy trình bắt buộc

1. Parse `$ARGUMENTS` thành các option CLI.
2. Thực thi:

```bash
bash scripts/run-liquibase-pipeline.sh $ARGUMENTS
```

3. Xác định file changeSet vừa tạo trong `liquibase/change-log/` theo ticket.
4. Nếu có file spec, đọc spec để ánh xạ yêu cầu business sang migration.
5. Cập nhật changeSet với:
   - `databaseChangeLog`
   - `changeSet.id`, `author`, `comment`
   - `changes` (DDL/DML cần thiết)
   - `rollback` nếu có thay đổi destructive
6. Không chỉnh sửa các migration cũ đã tồn tại cho ticket khác.
7. Trả kết quả gồm:
   - file đã tạo/sửa
   - tóm tắt SQL đã thêm
   - lưu ý rủi ro migration (nếu có)
