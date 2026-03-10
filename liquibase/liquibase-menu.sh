#!/usr/bin/env bash

########################################
# Liquibase Migration Menu
########################################

# --- CONFIG (chỉnh lại cho phù hợp môi trường của bạn) ---

# Đường dẫn thư mục liquibase (mặc định là thư mục chứa script)
BASE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# File changelog chính
CHANGELOG_FILE="changelog-master.yaml"

# File cấu hình liquibase.properties (nếu có, để trống nếu bạn dùng tham số dòng lệnh)
LIQUIBASE_PROPERTIES="${BASE_DIR}/liquibase.properties"

# Lệnh chạy Liquibase (có thể là 'liquibase', 'java -jar liquibase.jar', docker, v.v.)
# Ví dụ nếu bạn dùng CLI cài sẵn:
LIQUIBASE_CMD="liquibase"

# Nếu không dùng liquibase.properties, bạn có thể set thêm tham số ở đây:
# Ví dụ:
#   EXTRA_ARGS="--url=jdbc:mysql://localhost:3306/your_db --username=root --password=secret --driver=com.mysql.cj.jdbc.Driver"
EXTRA_ARGS=""

# -----------------------------------------------------------

BOLD="\033[1m"
NC="\033[0m"

function run_liquibase() {
  local action="$1"
  shift

  local cmd=()
  cmd+=("$LIQUIBASE_CMD")

  # Dùng liquibase.properties nếu tồn tại
  if [[ -f "$LIQUIBASE_PROPERTIES" ]]; then
    cmd+=("--defaultsFile=$LIQUIBASE_PROPERTIES")
  fi

  # Chỉ định changelog
  cmd+=("--changeLogFile=${BASE_DIR}/${CHANGELOG_FILE}")

  # Thêm extra args nếu có
  if [[ -n "$EXTRA_ARGS" ]]; then
    # shellcheck disable=SC2206
    extra_array=($EXTRA_ARGS)
    cmd+=("${extra_array[@]}")
  fi

  # Hành động chính (update, status, validate, ...)
  cmd+=("$action")

  # Tham số bổ sung cho action (nếu có, ví dụ rollbackCount, tag, ...)
  if [[ $# -gt 0 ]]; then
    cmd+=("$@")
  fi

  echo
  echo "----------------------------------------"
  echo "Running: ${cmd[*]}"
  echo "----------------------------------------"
  echo

  "${cmd[@]}"
}

while true; do
  clear
  echo -e "${BOLD}Liquibase Migration Menu${NC} - $(date '+%Y-%m-%d %H:%M:%S')"
  echo "----------------------------------------"
  echo "1) Update (apply changes)"
  echo "2) UpdateSQL (preview SQL)"
  echo "3) Status"
  echo "4) Validate"
  echo "5) Rollback last N changesets"
  echo "6) Tag database"
  echo "7) Rollback to tag"
  echo "8) History"
  echo "9) Generate Changelog (from existing DB)"
  echo "0) Exit"
  echo "----------------------------------------"
  read -rp "Select an option: " opt

  case "$opt" in
    1)
      run_liquibase "update"
      read -rp "Press Enter to continue..." _
      ;;
    2)
      run_liquibase "updateSQL"
      read -rp "Press Enter to continue..." _
      ;;
    3)
      run_liquibase "status"
      read -rp "Press Enter to continue..." _
      ;;
    4)
      run_liquibase "validate"
      read -rp "Press Enter to continue..." _
      ;;
    5)
      read -rp "Enter number of changesets to rollback (N): " n
      if [[ -n "$n" ]]; then
        run_liquibase "rollbackCount" "$n"
      else
        echo "N must not be empty."
      fi
      read -rp "Press Enter to continue..." _
      ;;
    6)
      read -rp "Enter tag name: " tag
      if [[ -n "$tag" ]]; then
        run_liquibase "tag" "$tag"
      else
        echo "Tag must not be empty."
      fi
      read -rp "Press Enter to continue..." _
      ;;
    7)
      read -rp "Enter tag to rollback to: " tag
      if [[ -n "$tag" ]]; then
        run_liquibase "rollback" "$tag"
      else
        echo "Tag must not be empty."
      fi
      read -rp "Press Enter to continue..." _
      ;;
    8)
      run_liquibase "history"
      read -rp "Press Enter to continue..." _
      ;;
    9)
      read -rp "Enter output changelog file name (e.g. db.changelog-initial.yaml): " out_file
      if [[ -n "$out_file" ]]; then
        # generateChangeLog ghi ra file; một số bản dùng flag --changeLogFile cho file output
        # Ở đây ta tạm dùng changeLogFile hiện tại và ghi đè bằng --outputFile nếu hỗ trợ
        run_liquibase "generateChangeLog" "--changeLogFile=${BASE_DIR}/${out_file}"
      else
        echo "File name must not be empty."
      fi
      read -rp "Press Enter to continue..." _
      ;;
    0)
      echo "Bye!"
      exit 0
      ;;
    *)
      echo "Invalid option."
      read -rp "Press Enter to continue..." _
      ;;
  esac
done

