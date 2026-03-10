#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MASTER_FILE="$ROOT_DIR/liquibase/changelog-master.yaml"
CHANGELOG_DIR="$ROOT_DIR/liquibase/change-log"
PIPELINE_DIR="$ROOT_DIR/_pipelines/liquibase"

TICKET=""
AUTHOR="agent"
TITLE=""
SPEC_PATH=""

usage() {
  cat <<'EOF'
Usage:
  bash scripts/run-liquibase-pipeline.sh --ticket <ticket-id> [options]

Options:
  --ticket <value>   Required. Example: ticket-123
  --author <value>   Optional. Default: agent
  --title <value>    Optional. Migration title/comment
  --spec <path>      Optional. Path to spec file (e.g. .specify/requirements/ticket-123.md)
  -h, --help         Show this help
EOF
}

normalize_ticket() {
  local raw="$1"
  echo "$raw" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9-]+/-/g; s/^-+//; s/-+$//; s/-+/-/g'
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --ticket)
      TICKET="${2:-}"
      shift 2
      ;;
    --author)
      AUTHOR="${2:-}"
      shift 2
      ;;
    --title)
      TITLE="${2:-}"
      shift 2
      ;;
    --spec)
      SPEC_PATH="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$TICKET" ]]; then
  echo "Error: --ticket is required" >&2
  usage
  exit 1
fi

TICKET="$(normalize_ticket "$TICKET")"
if [[ -z "$TICKET" ]]; then
  echo "Error: ticket is invalid after normalization" >&2
  exit 1
fi

if [[ ! -f "$MASTER_FILE" ]]; then
  echo "Error: master changelog not found: $MASTER_FILE" >&2
  exit 1
fi

mkdir -p "$CHANGELOG_DIR"
CHANGESET_FILE="$CHANGELOG_DIR/$TICKET.yaml"
CHANGESET_RELATIVE="change-log/$TICKET.yaml"
CHANGESET_ID="$TICKET-001"

if [[ -z "$TITLE" ]]; then
  TITLE="auto generated migration for $TICKET"
fi

if [[ ! -f "$CHANGESET_FILE" ]]; then
  cat > "$CHANGESET_FILE" <<EOF
databaseChangeLog:
  - changeSet:
      id: $CHANGESET_ID
      author: $AUTHOR
      comment: "$TITLE"
      changes:
        - sql:
            sql: |
              -- TODO: add migration SQL here
              -- Source: ${SPEC_PATH:-manual input}
EOF
  echo "Created: $CHANGESET_FILE"
else
  echo "Exists, skipped create: $CHANGESET_FILE"
fi

if ! grep -q "file: $CHANGESET_RELATIVE" "$MASTER_FILE"; then
  cat >> "$MASTER_FILE" <<EOF
  - include:
      file: $CHANGESET_RELATIVE
EOF
  echo "Updated master changelog: $MASTER_FILE"
else
  echo "Master changelog already includes: $CHANGESET_RELATIVE"
fi

SPEC_CONTENT=""
if [[ -n "$SPEC_PATH" ]]; then
  ABS_SPEC_PATH="$ROOT_DIR/$SPEC_PATH"
  if [[ -f "$ABS_SPEC_PATH" ]]; then
    SPEC_CONTENT="$(cat "$ABS_SPEC_PATH")"
  else
    SPEC_CONTENT="[Spec file not found at: $SPEC_PATH]"
  fi
fi

echo
echo "=============================================="
echo "Liquibase pipeline prepared successfully"
echo "- Steps: $PIPELINE_DIR/01-steps.md"
echo "- Rules: $PIPELINE_DIR/02-rules.md"
echo "- Prompt template: $PIPELINE_DIR/03-agent-prompt-template.md"
echo "- ChangeSet file: $CHANGESET_FILE"
echo "=============================================="
echo
echo "Use this prompt with Cursor Agent to complete the changeSet:"
echo ""
cat <<EOF
Bạn là senior database engineer.

Hãy tạo nội dung Liquibase changeSet YAML cho file: $CHANGESET_FILE

## Input
- Ticket: $TICKET
- Author: $AUTHOR
- Title: $TITLE
- Existing master changelog: liquibase/changelog-master.yaml
- Rules bắt buộc: _pipelines/liquibase/02-rules.md
- Steps tham chiếu: _pipelines/liquibase/01-steps.md
- Nội dung spec (nếu có):

$SPEC_CONTENT

## Yêu cầu output
1. Trả về duy nhất YAML hợp lệ cho Liquibase.
2. Dùng format databaseChangeLog/changeSet với id, author, comment, changes.
3. Nếu có destructive change, phải có rollback.
4. SQL phải rõ ràng và an toàn.
5. Không sửa các file khác ngoài $CHANGESET_FILE.
EOF
