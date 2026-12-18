<#
.SYNOPSIS
PowerShell runner for standalone skill repository aia-social-sentiment-brand-alert.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/aia-social-sentiment-brand-alert'
)

$ErrorActionPreference = 'Stop'
$SkillId = '465'
$SkillSlug = 'aia-social-sentiment-brand-alert'
$RepoUrl = 'https://github.com/vbc-official/aia-social-sentiment-brand-alert.git'

$RequiredInputs = @(
    @{ Field = 'Bộ từ khóa thương hiệu & Sản phẩm'; Detail = 'Tên thương hiệu, tên viết tắt, tên hay gõ sai chính tả, tên sản phẩm chủ lực và tên đối thủ cần đối chiếu.' },
    @{ Field = 'Danh sách kênh theo dõi'; Detail = 'Fanpage/Group công khai, kênh YouTube/TikTok chính thức, Google Alerts/RSS báo chí.' },
    @{ Field = 'Danh mục chủ đề (Aspect Tags)'; Detail = 'Chất lượng sản phẩm, Giá cả, Giao hàng, Thái độ CSKH, Ứng dụng/Website.' },
    @{ Field = 'Ngưỡng cảnh báo khủng hoảng'; Detail = 'Số lượng bình luận tiêu cực/giờ hoặc mức tương tác (like/share/comment) kích hoạt cảnh báo đỏ.' }
)
$Checklist = @(
    'Bộ từ khóa giám sát thương hiệu (bao gồm biến thể lỗi chính tả) và bộ lọc spam.',
    'Pipeline phân tích Sentiment & Aspect-based tiếng Việt theo cấu trúc JSON.',
    'Ma trận phân tầng cảnh báo khủng hoảng (Mức Vàng vs Mức Đỏ) gửi Slack/Telegram.',
    'Mẫu báo cáo Voice of Customer (VoC) hàng tuần theo chủ đề khen/chê.'
)

$WorkflowSteps = @(
    @{ Step = 'Thu thập và hợp nhất dữ liệu nhắc tên thương hiệu'; Actions = @('Kết nối API kênh sở hữu (bình luận FB/YouTube/TikTok) và nguồn RSS/thông báo web để gom toàn bộ nội dung mới về một bảng tập trung.', 'Khử trùng lặp theo `post_id`/`comment_id` và lọc bỏ các bình luận spam bán sim/cờ bạc hoặc tag tên bạn bè vô nghĩa.') },
    @{ Step = 'Phân tích Sắc thái (Sentiment) và Chủ đề (Aspect) bằng LLM'; Actions = @('Chạy phân loại theo lô (batch) trả về JSON: sentiment (Positive/Neutral/Negative), aspect_tags, sarcasm_flag và mức độ nghiêm trọng (1-5).', 'Áp dụng prompt chuyên biệt cho tiếng Việt mạng xã hội (ví dụ nhận diện ''chất lượng quá đỉnh ạ :)))'' ở ngữ cảnh mỉa mai hay khen thật dựa trên bài gốc).') },
    @{ Step = 'Tính điểm rủi ro khủng hoảng và phát hiện bất thường'; Actions = @('Tính chỉ số Net Sentiment Score theo giờ/ngày và theo dõi tỷ lệ bình luận tiêu cực tăng đột biến so với trung bình 7 ngày.', 'Kích hoạt Cảnh báo Đỏ ngay lập tức nếu xuất hiện bài viết tiêu cực có độ tương tác tăng nhanh hoặc chứa từ khóa nhạy cảm (ngộ độc, lừa đảo, kiện tụng, bóc phốt).') },
    @{ Step = 'Gửi cảnh báo kèm ngữ cảnh cho PR / CSKH xử lý'; Actions = @('Gửi tin nhắn vào nhóm Crisis Response (Slack/Telegram) kèm: link bài gốc, tóm tắt vấn đề, mức độ lan tỏa và gợi ý hướng phản hồi chuẩn.', 'Phân công người xử lý và theo dõi trạng thái (Đang xử lý / Đã giải quyết) ngay trên ticket.') },
    @{ Step = 'Xuất báo cáo Voice of Customer (VoC) hàng tuần'; Actions = @('Tổng hợp Top 5 điều khách hàng khen và Top 5 vấn đề bị phàn nàn nhiều nhất theo từng dòng sản phẩm.', 'Chuyển báo cáo VoC cho bộ phận Sản phẩm và Vận hành để cải tiến gốc rễ vấn đề.') }
)
$Rules = @(
    'Net Sentiment Score (NSS) = ((Positive_Count - Negative_Count) / Total_Non_Spam_Mentions) * 100.',
    'Điểm ưu tiên cảnh báo = Severity (1-5) * log10(1 + Engagement_Count); kích hoạt Alert khẩn nếu Severity >= 4 hoặc tốc độ tăng Negative > 3 lần trung bình.',
    'Quy tắc lọc nhiễu: Loại bỏ bình luận chỉ chứa emoji hoặc tag tên người khác trước khi tính tỷ lệ Sentiment để tránh làm loãng chỉ số.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Theo dõi sắc thái dư luận mạng xã hội và cảnh báo nhắc tên thương hiệu'
            Category = 'AI Agent, Tự động hóa & BI Dữ liệu'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
