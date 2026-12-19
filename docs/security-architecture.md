# Mô hình đe dọa trên dev

## Ranh giới tin cậy

~~~mermaid
flowchart LR
    U[Trình duyệt] --> CF[Cloudflare Proxy và WAF] --> LB[ALB] --> T[Traefik] --> K[Ứng dụng]
    K --> R[(RDS)]
    O[Operator] --> AC[Access và MFA] --> TN[Tunnel] --> D[Dashboard]
    GH[GitHub] --> WH[Webhook chính xác] --> TN
    TN --> AR[Argo CD]
    CP[Control plane] --> ENC[Backup đã mã hóa] --> B[(S3)]
~~~

Sơ đồ biểu diễn luồng logic. Connector chủ động kết nối ra Cloudflare. Dashboard và webhook dùng các điều kiện xác thực riêng. Xem [cấu hình edge](cloudflare-security-dev.md) và [ma trận quyền](https://github.com/Vinh5905/blog-gitops/blob/main/docs/access-matrix.md).

| Tài sản và nguy cơ | Biện pháp hiện có | Cách kiểm và rủi ro còn lại |
|---|---|---|
| Origin nhận traffic ngoài đường quản lý | SG giới hạn CIDR Cloudflare, TLS và hostname | Đối chiếu toàn bộ SG gắn ALB và listener. CIDR dùng chung chưa xác thực riêng zone |
| Tài khoản bị lạm dụng | Challenge trang auth, giới hạn tần suất đăng nhập, JWT | Kiểm Security Events, 401 và 403 nghiệp vụ. Challenge trang web không thay kiểm tra API |
| Phiên ứng dụng bị lộ | [Frontend](https://github.com/Vinh5905/blog_app_microservices/blob/main/blog-client/src/context/AuthContext.jsx) lưu JWT trong localStorage, xóa khi logout | Script chạy cùng origin có thể đọc token. Kiểm CSP và thời hạn token. Logout chưa thu hồi JWT phía server |
| Dữ liệu riêng bị cache | Tách asset có hash khỏi HTML và API | So Cache-Control và CF-Cache-Status từng lớp, dừng rollout khi thấy nội dung riêng bị chia sẻ |
| Tài khoản vận hành hoặc Pod nội bộ truy cập sai quyền | Access, MFA, JWT theo AUD, Role và NetworkPolicy của Rollouts | Kiểm tài khoản hợp lệ và bị từ chối, kiểm quyền thực tế. Giới hạn quyền quản trị nhãn Pod |
| Webhook giả hoặc thay đổi nguồn trái phép | HMAC, review PR, CI và digest | So delivery với log refresh, revision và operation. Chữ ký webhook không duyệt nội dung PR |
| Mất PKI, khóa hoặc snapshot | Tách bản mã hóa và quyền đọc, kiểm bộ backup | Thử phục hồi cô lập. Nếu control plane bị chiếm quyền, đánh giá cả khóa đang dùng tại runtime |

## Khi phát hiện bất thường

Ghi thời điểm, Ray ID, revision, phạm vi và người phụ trách. Giữ log đã che thông tin cá nhân. Tạm dừng phát hành liên quan, xác định credential bị ảnh hưởng và phối hợp thu hồi, thay thế theo quyền được giao. Lặp ca cho phép và từ chối sau sửa. Chỉ chia sẻ kết quả kiểm tra, tránh ghi cookie, URL chứa token, state hay khóa vào hồ sơ.
