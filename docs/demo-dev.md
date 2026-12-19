# Kịch bản bảo vệ BlogApp trong 15 phút

Một người trình bày luồng nghiệp vụ, một người theo dõi vận hành nếu có. Khi demo một mình, chuẩn bị sẵn các tab theo thứ tự. Dùng tài khoản thử, đóng trình quản lý mật khẩu, tắt thông báo và ẩn mọi token, cookie, email cá nhân.

## Chuẩn bị trước buổi demo

- Xác nhận [trạng thái dev](dev-power-state.md), context, node, Application và Rollout. Ghi giờ UTC và SHA thực tế theo [phiếu nghiệm thu](final-acceptance-dev.md).
- Mở web, PR nguồn, CI, PR digest, Argo CD, Rollouts và Grafana. Đăng nhập bằng quyền đã cấp. Chọn bài viết thử có thể dọn sau demo.
- Nếu cần demo Promote trực tiếp, chuẩn bị Green trước và xác nhận người có quyền quyết định. Nếu mọi Rollout đã ổn định, dùng bằng chứng lần phát hành đã lưu và ghi rõ thời điểm. Không tạo lỗi trên môi trường đang dùng.

| Phút | Người trình bày | Bằng chứng và điểm dừng |
|---|---|---|
| 0–2 | Giới thiệu đường web qua Cloudflare, ALB, Traefik và đường dashboard qua Tunnel | So sánh [hai ranh giới truy cập](security-architecture.md) |
| 2–4 | Đăng nhập, tạo bài và bình luận thử | Ghi ID, xác nhận hiển thị sau reload. Nếu lỗi, giữ mã HTTP và chuyển sang [triage](https://github.com/Vinh5905/blog-gitops/blob/main/docs/incident-triage.md) |
| 4–7 | Đi từ SHA nguồn đến CI, digest và PR GitOps | So log webhook với revision. Chỉ ra khác biệt giữa refresh và sync |
| 7–10 | Mở preview, AnalysisRun và active | Theo [release](https://github.com/Vinh5905/blog-gitops/blob/main/docs/release-dev.md). Chỉ Promote khi được giao và đủ điều kiện. Nếu lỗi, giữ Blue và trình bày Abort cùng revert |
| 10–12 | Tìm request vừa thực hiện trong Grafana | So thời điểm, service và Trace ID giữa log và trace. Nếu thiếu dữ liệu thì ghi rõ |
| 12–14 | Trình bày bài DR và chi phí | So marker, integrity, mốc phục hồi và [giới hạn phép đo](recovery-objectives.md). Dùng bằng chứng đã lưu |
| 14–15 | Chốt phạm vi | Nêu [điểm lỗi đơn](production-readiness.md), hướng nâng cấp và phần chưa kiểm |

Sau buổi demo, xóa bình luận rồi bài do mình tạo, xác nhận active và Argo CD ổn định. Ghi người quyết định, kết quả và việc còn mở. Nếu Blue chưa về 0, tiếp tục theo dõi ngoài thời lượng thuyết trình. Chỉ tắt dev khi có lịch hoặc yêu cầu.
