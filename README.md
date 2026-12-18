# Theo dõi sắc thái dư luận mạng xã hội và cảnh báo nhắc tên thương hiệu

> **Nhóm chuyên môn:** AI Agent, Tự động hóa & BI Dữ liệu | **Kho độc lập:** `vbc-official/aia-social-sentiment-brand-alert` | **Giấy phép:** MIT

Xây dựng hệ thống Social Listening gọn nhẹ tự động gom bình luận, bài viết nhắc tên thương hiệu/sản phẩm từ các kênh công khai hoặc kênh sở hữu, phân tích sắc thái (Tích cực/Trung tính/Tiêu cực), phát hiện sớm nguy cơ khủng hoảng truyền thông và cảnh báo tức thì.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Theo dõi sắc thái dư luận mạng xã hội và cảnh báo nhắc tên thương hiệu** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Thương hiệu có lượng bình luận và bài nhắc tên rải rác trên Fanpage, TikTok, YouTube, diễn đàn, báo chí nhưng đội Marketing không thể đọc hết mỗi ngày.
- Doanh nghiệp cần phát hiện sớm các bình luận phốt, khiếu nại lan truyền (viral negative) trong vòng 15-30 phút để xử lý kịp thời trước khi bùng phát khủng hoảng.
- Cần tổng hợp định kỳ hàng tuần những điểm khách hàng khen/chê nhiều nhất về sản phẩm mới ra mắt.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `aia-social-sentiment-brand-alert` để thực hiện: Theo dõi sắc thái dư luận mạng xã hội và cảnh báo nhắc tên thương hiệu."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Theo dõi sắc thái dư luận mạng xã hội và cảnh báo nhắc tên thương hiệu."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Theo dõi sắc thái dư luận mạng xã hội và cảnh báo nhắc tên thương hiệu."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Nguyên tắc Social Listening hợp lệ: sử dụng API chính thức của nền tảng sở hữu (Meta Graph API, YouTube Data API) hoặc nguồn RSS/báo chí/công cụ Social Listening được cấp phép.
- Khung phân loại khủng hoảng truyền thông 3 cấp độ theo mức độ lan tỏa (Tương tác/Chia sẻ) và tính nghiêm trọng của chủ đề (Chất lượng SP, Thái độ nhân viên, Pháp lý).
- Xử lý ngôn ngữ mạng tiếng Việt: nhận diện tiếng lóng, viết tắt, bình luận mỉa mai (sarcasm) và lọc bỏ bình luận spam/seeding.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Bộ từ khóa thương hiệu & Sản phẩm** | Tên thương hiệu, tên viết tắt, tên hay gõ sai chính tả, tên sản phẩm chủ lực và tên đối thủ cần đối chiếu. |
| **Danh sách kênh theo dõi** | Fanpage/Group công khai, kênh YouTube/TikTok chính thức, Google Alerts/RSS báo chí. |
| **Danh mục chủ đề (Aspect Tags)** | Chất lượng sản phẩm, Giá cả, Giao hàng, Thái độ CSKH, Ứng dụng/Website. |
| **Ngưỡng cảnh báo khủng hoảng** | Số lượng bình luận tiêu cực/giờ hoặc mức tương tác (like/share/comment) kích hoạt cảnh báo đỏ. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Bộ từ khóa thương hiệu & Sản phẩm": "<Tên thương hiệu, tên viết tắt, tên hay gõ sai ch>",
  "Danh sách kênh theo dõi": "<Fanpage/Group công khai, kênh YouTube/TikTok chí>",
  "Danh mục chủ đề (Aspect Tags)": "<Chất lượng sản phẩm, Giá cả, Giao hàng, Thái độ >",
  "Ngưỡng cảnh báo khủng hoảng": "<Số lượng bình luận tiêu cực/giờ hoặc mức tương t>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Thu thập và hợp nhất dữ liệu nhắc tên thương hiệu
  - Kết nối API kênh sở hữu (bình luận FB/YouTube/TikTok) và nguồn RSS/thông báo web để gom toàn bộ nội dung mới về một bảng tập trung.
  - Khử trùng lặp theo `post_id`/`comment_id` và lọc bỏ các bình luận spam bán sim/cờ bạc hoặc tag tên bạn bè vô nghĩa.

### Bước 2: Phân tích Sắc thái (Sentiment) và Chủ đề (Aspect) bằng LLM
  - Chạy phân loại theo lô (batch) trả về JSON: sentiment (Positive/Neutral/Negative), aspect_tags, sarcasm_flag và mức độ nghiêm trọng (1-5).
  - Áp dụng prompt chuyên biệt cho tiếng Việt mạng xã hội (ví dụ nhận diện 'chất lượng quá đỉnh ạ :)))' ở ngữ cảnh mỉa mai hay khen thật dựa trên bài gốc).

### Bước 3: Tính điểm rủi ro khủng hoảng và phát hiện bất thường
  - Tính chỉ số Net Sentiment Score theo giờ/ngày và theo dõi tỷ lệ bình luận tiêu cực tăng đột biến so với trung bình 7 ngày.
  - Kích hoạt Cảnh báo Đỏ ngay lập tức nếu xuất hiện bài viết tiêu cực có độ tương tác tăng nhanh hoặc chứa từ khóa nhạy cảm (ngộ độc, lừa đảo, kiện tụng, bóc phốt).

### Bước 4: Gửi cảnh báo kèm ngữ cảnh cho PR / CSKH xử lý
  - Gửi tin nhắn vào nhóm Crisis Response (Slack/Telegram) kèm: link bài gốc, tóm tắt vấn đề, mức độ lan tỏa và gợi ý hướng phản hồi chuẩn.
  - Phân công người xử lý và theo dõi trạng thái (Đang xử lý / Đã giải quyết) ngay trên ticket.

### Bước 5: Xuất báo cáo Voice of Customer (VoC) hàng tuần
  - Tổng hợp Top 5 điều khách hàng khen và Top 5 vấn đề bị phàn nàn nhiều nhất theo từng dòng sản phẩm.
  - Chuyển báo cáo VoC cho bộ phận Sản phẩm và Vận hành để cải tiến gốc rễ vấn đề.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Net Sentiment Score (NSS) = ((Positive_Count - Negative_Count) / Total_Non_Spam_Mentions) * 100.
- Điểm ưu tiên cảnh báo = Severity (1-5) * log10(1 + Engagement_Count); kích hoạt Alert khẩn nếu Severity >= 4 hoặc tốc độ tăng Negative > 3 lần trung bình.
- Quy tắc lọc nhiễu: Loại bỏ bình luận chỉ chứa emoji hoặc tag tên người khác trước khi tính tỷ lệ Sentiment để tránh làm loãng chỉ số.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Đếm cả bình luận seeding nội bộ hoặc spam quảng cáo vào tỷ lệ tích cực/tiêu cực làm sai lệch bức tranh dư luận.
- [!] Không truyền ngữ cảnh bài viết gốc khi phân tích bình luận trả lời khiến AI hiểu sai câu nói ngắn như 'Quá tuyệt vời!' dưới một bài phốt.
- [!] Cảnh báo quá nhiều ca tiêu cực nhỏ lẻ (1 người chê đắt) vào kênh khẩn cấp gây chai lì cảnh báo.

### Checklist đầu ra bắt buộc
- [ ] Bộ từ khóa giám sát thương hiệu (bao gồm biến thể lỗi chính tả) và bộ lọc spam.
- [ ] Pipeline phân tích Sentiment & Aspect-based tiếng Việt theo cấu trúc JSON.
- [ ] Ma trận phân tầng cảnh báo khủng hoảng (Mức Vàng vs Mức Đỏ) gửi Slack/Telegram.
- [ ] Mẫu báo cáo Voice of Customer (VoC) hàng tuần theo chủ đề khen/chê.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/aia-social-sentiment-brand-alert.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\aia-social-sentiment-brand-alert` (Windows) hoặc `~/.gemini/config/plugins/aia-social-sentiment-brand-alert` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/aia-social-sentiment-brand-alert/` vào `.agents/skills/aia-social-sentiment-brand-alert` hoặc `.claude/skills/aia-social-sentiment-brand-alert`.

### Cấu trúc tệp trong Repository
```text
aia-social-sentiment-brand-alert/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/aia-social-sentiment-brand-alert/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
