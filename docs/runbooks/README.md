# BlogApp dev runbooks

**Khi diễn tập** · Đọc [bước 11.6](../final-acceptance-dev.md) và chốt mục tiêu dữ liệu trước khi phục hồi. Dùng runbook 05 cho dữ liệu MySQL, 06 cho volume Grafana, 07 cho trạng thái Kubernetes và 08 cho cảnh báo backup. Ghi lại cả thời điểm bắt đầu, thời điểm xác minh nghiệp vụ và tài nguyên đã dọn.

Các bước chạy thủ công để dựng và vận hành môi trường dev. Đọc [tiến độ dev](../tien-do-dev.md) trước khi mở lại môi trường; trang này ghi rõ code đã có, kết quả đã nhận và phần còn chờ.

- [Giám sát backup và bảo trì dev](08-backup-monitoring.md) — kiểm tra Slack, heartbeat và thời hạn bảo trì trước khi tắt dev.
- [DR control plane và đồng bộ Terraform](07-control-plane-dr.md) — bằng chứng, giới hạn và rollback.
- [Snapshot Grafana và restore PVC khác AZ](06-ebs-grafana-cross-az.md) — nghiệm thu storage và SQLite.
- [RDS PITR và phục hồi chọn lọc](05-rds-pitr-selective-recovery.md) — nghiệm thu 1.000 bản ghi ngày 16/12.
- [Phục hồi khóa SOPS](04-sops-recovery.md) — kiểm tra và giải mã bản GPG trên máy mới.
- [Phục hồi Terraform state](03-terraform-state-recovery.md) — chọn phiên bản S3, thử plan trên bản sao local và xử lý lỗi KMS.
- [Chuẩn bị automation host](01-automation-host.md) — mở phiên SSM, cài công cụ và tạo Python virtualenv cho Ansible.
- [Publish tài liệu OIDC](02-oidc-public-documents.md) — đọc discovery/JWKS từ control plane, ghi JSON trên automation và upload S3.

## Vận hành sau bootstrap

| Tình huống | Kiểm tra đầu tiên |
|---|---|
| Bật lại dev | Đọc [lịch sử bật/tắt](../dev-power-state.md), xác nhận đúng tài khoản, ASG từng AZ và trạng thái RDS trước khi thay đổi capacity. |
| Worker không tăng hoặc chậm giảm | Đối chiếu [min/max, discovery tags và role](../worker-pools-per-az.md) với Pod Pending, log Autoscaler và ASG activity cùng thời điểm. |
| Bắt đầu thử khôi phục | Dùng [phiếu nghiệm thu](../04-nghiem-thu-va-van-hanh.md) để ghi nguồn backup, đích thử và số đo. Không dùng tài nguyên dev đang phục vụ làm đích restore. |
