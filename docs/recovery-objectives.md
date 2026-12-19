# Đo mất dữ liệu và thời gian phục hồi

**Phạm vi dev.** Các bài dưới kiểm những lớp khác nhau. RPO và RTO là mục tiêu cần thống nhất trước bài thử. Ghi riêng độ mất dữ liệu và thời gian khôi phục thực đo. Chưa có cam kết SLA từ các mốc này.

| Kịch bản | Bằng chứng hiện có | Điểm xác nhận phục hồi | Số đo còn thiếu |
|---|---|---|---|
| [Terraform state](runbooks/03-terraform-state-recovery.md) | Runbook nối lại state và tài nguyên | Đúng backend, địa chỉ và plan đã giải thích | Version tốt cuối, lúc mất và lúc quản lý lại được |
| [Khóa SOPS](runbooks/04-sops-recovery.md) | Quy trình phục hồi khóa từ bản mã hóa | Giải mã fixture phù hợp recipient trong vùng tin cậy, không ghi plaintext vào log | Phiên bản khóa và thời gian gián đoạn |
| [RDS PITR](runbooks/05-rds-pitr-selective-recovery.md) | 16/12 phục hồi 1.000 cặp id và title trong bảng lab | Đủ bản ghi, không ghi đè thay đổi hợp lệ, đọc lại được | Commit tốt cuối, lúc xóa, lúc xác minh xong |
| [Grafana EBS](runbooks/06-ebs-grafana-cross-az.md) | 16/12 checksum marker và SQLite integrity trên volume khác AZ | Thêm đăng nhập và truy vấn datasource từ Grafana phục hồi | Lần ghi cuối và lúc UI phục vụ lại |
| [Control plane](runbooks/07-control-plane-dr.md) | 16/12 backup 02:34:13 UTC, 59 Pod Ready lúc 03:33:25 UTC | API, Secret đọc được, node Ready, controller và HTTPS hoạt động | Lúc mất dịch vụ và lần ghi cuối còn phục hồi được |
| [Backup định kỳ](runbooks/08-backup-monitoring.md) | Giám sát tuổi và tính đầy đủ | Kiểm bộ hoàn chỉnh, giải mã, thử restore riêng | Tuổi backup đo được tại thời điểm sự cố |

Khoảng từ snapshot đến khi Pod Ready gồm thời gian thực hành. Đừng lấy khoảng đó làm RTO. Lịch sáu giờ có thể bị gián đoạn khi dev nghỉ hoặc upload thất bại.

## Phiếu cho từng lần diễn tập

- Ghi mục tiêu RPO/RTO, người phụ trách, phạm vi, thủ tục dừng và nơi giữ bằng chứng.
- Dùng cùng UTC cho T0 lúc mất dịch vụ, T1 lúc phát hiện, T2 lúc bắt đầu khôi phục, T3 lúc nghiệp vụ đạt. Ghi Tdata là lúc commit mới nhất trước T0 được xác nhận còn trong bản phục hồi.
- Độ lùi dữ liệu quan sát bằng T0 trừ Tdata. Nếu chỉ có marker thưa, ghi giới hạn độ chính xác và số bản ghi mất. Thời gian gián đoạn bằng T3 trừ T0. Thời gian xử lý bằng T3 trừ T2.
- Ví dụ giả lập với Tdata 09:57, T0 10:00 và T3 10:22 cùng ngày cho độ lùi 3 phút và gián đoạn 22 phút. Thiếu mốc thì ghi chưa đo.
- Lưu kết quả theo từng lớp, bằng chứng dọn tài nguyên lab và khả năng rollback. Khi sự cố liên quan nhiều lớp, đo đến lúc nghiệp vụ cuối cùng đạt thay vì cộng các khoảng chồng nhau.
