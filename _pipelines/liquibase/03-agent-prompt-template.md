# Agent Prompt Template - Liquibase ChangeSet

Dùng template này khi yêu cầu Cursor Agent sinh nội dung migration.

---

Bạn là senior database engineer.

Hãy tạo nội dung Liquibase changeSet YAML cho file: `{{CHANGESET_FILE}}`

## Input

- Ticket: `{{TICKET}}`
- Author: `{{AUTHOR}}`
- Title: `{{TITLE}}`
- Existing master changelog: `liquibase/changelog-master.yaml`
- Rules bắt buộc: `_pipelines/liquibase/02-rules.md`
- Steps tham chiếu: `_pipelines/liquibase/01-steps.md`
- Nội dung spec (nếu có):

```text
{{SPEC_CONTENT}}
```

## Yêu cầu output

1. Trả về **duy nhất** YAML hợp lệ cho Liquibase.
2. Dùng format:
   - `databaseChangeLog`
   - `changeSet` với `id`, `author`, `comment`, `changes`
3. Nếu có destructive change, phải có `rollback`.
4. SQL phải rõ ràng và an toàn.
5. Không sửa các file khác ngoài `{{CHANGESET_FILE}}`.

---
