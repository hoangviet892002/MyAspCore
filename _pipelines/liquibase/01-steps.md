# Liquibase Pipeline Steps

## Step 1 - Thu thập input + khai báo tag flag rollback

Bắt buộc có:

- `ticket` (vd: `ticket-123`)
- `author` (vd: `hoangviet`)
- `title` mô tả ngắn migration
- `rollback_tag_flag` (vd: `pre-ticket-123`)

Khuyến nghị có:

- `spec` path tới file trong `.specify` để làm nguồn business requirement.

Yêu cầu cho `rollback_tag_flag`:

- Tag phải được tạo **trước khi apply migration mới**.
- Dùng naming rõ ràng, ví dụ: `pre-<ticket>` hoặc `<env>-pre-<ticket>`.
- Khi cần rollback, rollback về đúng tag này để hoàn tác **toàn bộ changeSet đã chạy sau tag đó**.

Ví dụ lệnh Liquibase:

```bash
liquibase tag <rollback_tag_flag>
liquibase update
# Khi cần rollback toàn bộ các bản chạy sau tag:
liquibase rollback <rollback_tag_flag>
```

## Step 2 - Chuẩn hóa tên file

- File changeSet phải đặt tại: `liquibase/change-log/<ticket>.yaml`
- `<ticket>` chỉ dùng ký tự: `a-z`, `0-9`, `-`

## Step 3 - Sinh changeSet stub

Tạo YAML với cấu trúc:

- `databaseChangeLog`
- `changeSet.id`: `<ticket>-001`
- `changeSet.author`: `<author>`
- `comment`: chứa `title`
- `changes`: tối thiểu một block SQL để agent hoàn thiện

## Step 4 - Cập nhật changelog master

File cần cập nhật: `liquibase/changelog-master.yaml`

Nếu chưa tồn tại include thì thêm:

```yaml
  - include:
      file: change-log/<ticket>.yaml
```

## Step 5 - Review rule trước khi chạy update

Đối chiếu với `02-rules.md`:

- ID duy nhất
- rollback hợp lệ (nếu có destructive changes)
- không sửa file changeSet đã chạy production

## Step 6 - Agent hoàn thiện migration

Dùng prompt ở `03-agent-prompt-template.md`, nạp thêm nội dung `.specify` (nếu có) để Cursor Agent tạo SQL/DDL đúng domain.
