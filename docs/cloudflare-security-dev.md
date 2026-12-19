# Giai đoạn 10 · Cloudflare Security trên dev

Nghiệm thu ngày 19/12/2026, khoảng 14 giờ Việt Nam. [Kế hoạch](ke-hoach-hoan-thien-dev.md) · [GitOps](https://github.com/Vinh5905/blog-gitops/pull/82)

## Đường đi của yêu cầu

Trình duyệt → blogapp-dev.todicode.tech → Cloudflare proxy → ALB HTTPS với ACM wildcard → Traefik → blog-client hoặc API Gateway. Dashboard đi qua Access và Tunnel riêng. Dùng hostname mới cho smoke test và k6.

- Infra #28–30 áp dụng allowlist rồi gỡ truy cập công khai và đổi chứng chỉ mặc định. So khớp với https://www.cloudflare.com/ips-v4 cho kết quả 15 CIDR trên mỗi cổng TCP 80 và 443, không có IPv6 inbound. Kết nối trực tiếp ALB với SNI ứng dụng từ máy ngoài bị timeout sau 4 giây. Cả ba target healthy. Terraform plan foundation và cluster đều trả 0 với detailed-exitcode.
- Đã xóa riêng CNAME DNS only dev.blogapp.todicode.tech. Truy vấn CNAME tới moura.ns.cloudflare.com chỉ còn SOA. Giữ ACM cũ chưa gắn, bản ghi xác thực, OIDC và ba dashboard. Allowlist xác nhận mạng nguồn Cloudflare. Chưa xác thực riêng zone bằng mTLS.
- Infra #31 (9abfb58) tắt Ingress webhook cũ. So sánh Helm 10.17.1 chỉ mất Ingress argocd-server. Đã gỡ đúng tài nguyên live, chưa nâng cấp release Helm. Dùng values mới khi bootstrap lại. Ngày 19/12, [GitOps #83](https://github.com/Vinh5905/blog-gitops/blob/main/docs/github-webhook-dev.md) xác nhận route mới qua Tunnel nhận push main và refresh sau khoảng 3 giây. Giữ polling dự phòng. Chưa đọc được mã HTTP của delivery thật từ GitHub.

## Bằng chứng tại edge

| Kiểm tra | Kết quả |
|---|---|
| GET / | 200 HTML, DYNAMIC, CSP enforcement, nosniff, DENY, strict-origin-when-cross-origin, camera/microphone/geolocation bị tắt, HSTS 300 giây |
| JS và CSS có hash | Cả hai 200 HIT. Khi đổi nội dung phải đổi tên file. Purge edge không xóa cache trình duyệt. |
| GET /login và /signup trực tiếp | curl nhận 403 và cf-mitigated challenge. Sự kiện /signup có Ray ID a6c44c613f459fe0 do Custom rules. Điều hướng SPA có thể không tạo GET mới. |
| API bài viết thiếu JWT | 401 JSON, DYNAMIC. JWT sai cũng trả 401. |
| Rate Limiting | /api/auth/login theo IP, 5 lần trong 10 giây, Block 10 giây. Năm OPTIONS trả 200, lần sáu 429 (a6c48ddf7efc20ff-HKG), sau đó 200. Rule chỉ lọc path nên đếm cả OPTIONS và các hostname được proxy khác cùng đường dẫn. |
| WAF | Block Sensitive Paths và Managed Challenge Auth Pages Active. Đã bỏ rule thử. Managed ruleset mặc định theo ảnh dashboard. Bot Fight Mode tắt ở ảnh cuối. Không thử tải DDoS, không nâng gói Free. |

## Triển khai và kiểm tra lại

GitOps #81 (5a86da2) sync riêng ba ConfigMap. Giữ origin HTTPS mới và localhost 127.0.0.1 cổng 18080. GitOps #82 (e550af6) đổi restartTrigger, giữ digest. Ba Job migration hoàn tất. Khi ba JVM cùng khởi động trên một worker, CPU chạm 100% rồi giảm còn 18%. Các Pod Ready với 0 restart trước Promote. Nên triển khai lần lượt nếu thiếu CPU.

| Backend | Blue đã về 0 | Green active | AnalysisRun Successful |
|---|---|---|---|
| commentservice | fb6f6cd85 | dfbb55dd5 | commentservice-dfbb55dd5-4-pre |
| postservice | 597d57d4fb | ffb7dcd4b | postservice-ffb7dcd4b-8-pre |
| userauthservice | 768bd9f765 | 5d9df888c7 | userauthservice-5d9df888c7-4-pre |

OPTIONS tới từng Service preview rồi active cho phép origin mới (200 kèm Access-Control-Allow-Origin), từ chối origin cũ (403). Gateway nội bộ và HTTPS công khai cùng trả 200 thiếu header này cho cả hai origin. Trình duyệt chỉ cần same-origin cho luồng đã thử. Chưa chứng minh frontend chạy khác origin gọi được API.

Promote thủ công sau BlueGreenPause. Đã đối chiếu selector và kiểm Blue sau 180 giây. 5/5 Rollout Healthy, 16/16 Application Synced và Healthy. Smoke HTTPS Python qua proxy kiểm hai người dùng, đăng ký, đăng nhập, tạo và đọc bài cùng bình luận, xóa chéo trả 403, chủ sở hữu xóa trả 204. Hai lần Bash dừng do curl 43 trên Windows. Đã dọn dữ liệu thử và đóng phiên chuyển tiếp SSM.

~~~bash
base=https://blogapp-dev.todicode.tech
for path in / /login /signup /api/post/getAllPosts; do
  curl -sS -D - "$base$path" | grep -Ei '^(HTTP/|cf-ray:|cf-mitigated:|cf-cache-status:|content-security-policy:|strict-transport-security:)'
done
~~~

## Hoàn nguyên

Nếu rule chặn nhầm, tắt riêng rule đó và thử lại trên hostname mới. Nếu Green lỗi trước chuyển traffic, Abort rồi revert Git. Sau cutover, khôi phục giá trị ConfigMap bằng PR, sync config trước khi đổi restartTrigger mới, kiểm preview và Promote lại. Giữ allowlist. Chỉ phục hồi hostname cũ khi đã có TLS, Ingress, CORS và proxy tương thích. CNAME trước đây trỏ blogapp-dev-edge-1996777813.ap-southeast-1.elb.amazonaws.com với TTL Auto. Khôi phục riêng DNS không đủ để phục vụ web.
