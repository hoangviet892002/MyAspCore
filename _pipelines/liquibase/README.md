# Liquibase ChangeSet Pipeline

Pipeline này chuẩn hóa quy trình tạo file Liquibase `changeSet` để Cursor Agent có thể chạy ổn định, nhất quán và dễ review.

## Mục tiêu

- Dùng nguồn yêu cầu từ `.specify` (nếu có) hoặc input thủ công.
- Sinh ra 1 file `changeSet` YAML theo template chuẩn.
- Tự động cập nhật `liquibase/changelog-master.yaml` với `include` mới.
- Có rule rõ ràng để tránh sai sót migration.

## Cấu trúc pipeline

- `01-steps.md`: Các bước thực thi.
- `02-rules.md`: Rule bắt buộc khi viết Liquibase changeSet.
- `03-agent-prompt-template.md`: Prompt template để Cursor Agent sinh nội dung migration.

## Cách chạy nhanh

Từ root project:

```bash
bash scripts/run-liquibase-pipeline.sh
```

Hoặc truyền tham số:

```bash
bash scripts/run-liquibase-pipeline.sh \
  --ticket ticket-123 \
  --author hoangviet \
  --spec .specify/requirements/ticket-123.md \
  --title "create user table"
```

Script sẽ:

1. Tạo file stub tại `liquibase/change-log/<ticket>.yaml`.
2. Cập nhật `liquibase/changelog-master.yaml` nếu chưa có include.
3. In ra prompt gợi ý để agent hoàn thiện SQL/DDL trong changeSet.
