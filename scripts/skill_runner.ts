import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
