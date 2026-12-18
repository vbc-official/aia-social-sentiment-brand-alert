#!/usr/bin/env python3
"""Python runner and input validator for aia-social-sentiment-brand-alert."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "465",
  "slug": "aia-social-sentiment-brand-alert",
  "title": "Theo dõi sắc thái dư luận mạng xã hội và cảnh báo nhắc tên thương hiệu",
  "description": "Xây dựng hệ thống Social Listening gọn nhẹ tự động gom bình luận, bài viết nhắc tên thương hiệu/sản phẩm từ các kênh công khai hoặc kênh sở hữu, phân tích sắc thái (Tích cực/Trung tính/Tiêu cực), phát hiện sớm nguy cơ khủng hoảng truyền thông và cảnh báo tức thì.",
  "category": "AI Agent, Tự động hóa & BI Dữ liệu",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Bộ từ khóa thương hiệu & Sản phẩm",
      "detail": "Tên thương hiệu, tên viết tắt, tên hay gõ sai chính tả, tên sản phẩm chủ lực và tên đối thủ cần đối chiếu."
    },
    {
      "field": "Danh sách kênh theo dõi",
      "detail": "Fanpage/Group công khai, kênh YouTube/TikTok chính thức, Google Alerts/RSS báo chí."
    },
    {
      "field": "Danh mục chủ đề (Aspect Tags)",
      "detail": "Chất lượng sản phẩm, Giá cả, Giao hàng, Thái độ CSKH, Ứng dụng/Website."
    },
    {
      "field": "Ngưỡng cảnh báo khủng hoảng",
      "detail": "Số lượng bình luận tiêu cực/giờ hoặc mức tương tác (like/share/comment) kích hoạt cảnh báo đỏ."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Thu thập và hợp nhất dữ liệu nhắc tên thương hiệu",
      "actions": [
        "Kết nối API kênh sở hữu (bình luận FB/YouTube/TikTok) và nguồn RSS/thông báo web để gom toàn bộ nội dung mới về một bảng tập trung.",
        "Khử trùng lặp theo `post_id`/`comment_id` và lọc bỏ các bình luận spam bán sim/cờ bạc hoặc tag tên bạn bè vô nghĩa."
      ]
    },
    {
      "stepTitle": "Phân tích Sắc thái (Sentiment) và Chủ đề (Aspect) bằng LLM",
      "actions": [
        "Chạy phân loại theo lô (batch) trả về JSON: sentiment (Positive/Neutral/Negative), aspect_tags, sarcasm_flag và mức độ nghiêm trọng (1-5).",
        "Áp dụng prompt chuyên biệt cho tiếng Việt mạng xã hội (ví dụ nhận diện 'chất lượng quá đỉnh ạ :)))' ở ngữ cảnh mỉa mai hay khen thật dựa trên bài gốc)."
      ]
    },
    {
      "stepTitle": "Tính điểm rủi ro khủng hoảng và phát hiện bất thường",
      "actions": [
        "Tính chỉ số Net Sentiment Score theo giờ/ngày và theo dõi tỷ lệ bình luận tiêu cực tăng đột biến so với trung bình 7 ngày.",
        "Kích hoạt Cảnh báo Đỏ ngay lập tức nếu xuất hiện bài viết tiêu cực có độ tương tác tăng nhanh hoặc chứa từ khóa nhạy cảm (ngộ độc, lừa đảo, kiện tụng, bóc phốt)."
      ]
    },
    {
      "stepTitle": "Gửi cảnh báo kèm ngữ cảnh cho PR / CSKH xử lý",
      "actions": [
        "Gửi tin nhắn vào nhóm Crisis Response (Slack/Telegram) kèm: link bài gốc, tóm tắt vấn đề, mức độ lan tỏa và gợi ý hướng phản hồi chuẩn.",
        "Phân công người xử lý và theo dõi trạng thái (Đang xử lý / Đã giải quyết) ngay trên ticket."
      ]
    },
    {
      "stepTitle": "Xuất báo cáo Voice of Customer (VoC) hàng tuần",
      "actions": [
        "Tổng hợp Top 5 điều khách hàng khen và Top 5 vấn đề bị phàn nàn nhiều nhất theo từng dòng sản phẩm.",
        "Chuyển báo cáo VoC cho bộ phận Sản phẩm và Vận hành để cải tiến gốc rễ vấn đề."
      ]
    }
  ],
  "rules": [
    "Net Sentiment Score (NSS) = ((Positive_Count - Negative_Count) / Total_Non_Spam_Mentions) * 100.",
    "Điểm ưu tiên cảnh báo = Severity (1-5) * log10(1 + Engagement_Count); kích hoạt Alert khẩn nếu Severity >= 4 hoặc tốc độ tăng Negative > 3 lần trung bình.",
    "Quy tắc lọc nhiễu: Loại bỏ bình luận chỉ chứa emoji hoặc tag tên người khác trước khi tính tỷ lệ Sentiment để tránh làm loãng chỉ số."
  ],
  "pitfalls": [
    "Đếm cả bình luận seeding nội bộ hoặc spam quảng cáo vào tỷ lệ tích cực/tiêu cực làm sai lệch bức tranh dư luận.",
    "Không truyền ngữ cảnh bài viết gốc khi phân tích bình luận trả lời khiến AI hiểu sai câu nói ngắn như 'Quá tuyệt vời!' dưới một bài phốt.",
    "Cảnh báo quá nhiều ca tiêu cực nhỏ lẻ (1 người chê đắt) vào kênh khẩn cấp gây chai lì cảnh báo."
  ],
  "checklist": [
    "Bộ từ khóa giám sát thương hiệu (bao gồm biến thể lỗi chính tả) và bộ lọc spam.",
    "Pipeline phân tích Sentiment & Aspect-based tiếng Việt theo cấu trúc JSON.",
    "Ma trận phân tầng cảnh báo khủng hoảng (Mức Vàng vs Mức Đỏ) gửi Slack/Telegram.",
    "Mẫu báo cáo Voice of Customer (VoC) hàng tuần theo chủ đề khen/chê."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
