#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="465"
SKILL_SLUG="aia-social-sentiment-brand-alert"
REPO_URL="https://github.com/vbc-official/aia-social-sentiment-brand-alert.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Bộ từ khóa thương hiệu & Sản phẩm" "Tên thương hiệu, tên viết tắt, tên hay gõ sai chính tả, tên sản phẩm chủ lực và tên đối thủ cần đối chiếu."
  printf '  - %s: %s\n' "Danh sách kênh theo dõi" "Fanpage/Group công khai, kênh YouTube/TikTok chính thức, Google Alerts/RSS báo chí."
  printf '  - %s: %s\n' "Danh mục chủ đề (Aspect Tags)" "Chất lượng sản phẩm, Giá cả, Giao hàng, Thái độ CSKH, Ứng dụng/Website."
  printf '  - %s: %s\n' "Ngưỡng cảnh báo khủng hoảng" "Số lượng bình luận tiêu cực/giờ hoặc mức tương tác (like/share/comment) kích hoạt cảnh báo đỏ."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bộ từ khóa giám sát thương hiệu (bao gồm biến thể lỗi chính tả) và bộ lọc spam."
  printf '%s\n' "2. [ ] Pipeline phân tích Sentiment & Aspect-based tiếng Việt theo cấu trúc JSON."
  printf '%s\n' "3. [ ] Ma trận phân tầng cảnh báo khủng hoảng (Mức Vàng vs Mức Đỏ) gửi Slack/Telegram."
  printf '%s\n' "4. [ ] Mẫu báo cáo Voice of Customer (VoC) hàng tuần theo chủ đề khen/chê."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
