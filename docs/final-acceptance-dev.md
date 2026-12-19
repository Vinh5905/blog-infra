# Bước 11 · Nghiệm thu cuối trên dev

Tài liệu cho 11.6–11.9 · [Chi phí](cost-dev.md) · [RPO và RTO](recovery-objectives.md) · [Mô hình đe dọa](security-architecture.md) · [Giới hạn dev](production-readiness.md) · [Demo 15 phút](demo-dev.md)

**Đang thực hiện.** Các số liệu dưới đây là mốc đối chiếu ngày 19/12/2026 theo giờ Việt Nam. Chưa có kết quả cho toàn bộ bài demo liên hoàn.

## 11.1 · Mốc đối chiếu

| Repo và revision | Ý nghĩa |
|---|---|
| [Source 1d2a953](https://github.com/Vinh5905/blog_app_microservices/commit/1d2a953) | Frontend có cache theo hash. Backend và Flyway vẫn từ e947c8b. |
| [GitOps ee24e97](https://github.com/Vinh5905/blog-gitops/commit/ee24e97) | 16/16 Synced và Healthy sau PR tài liệu. [Release values](https://github.com/Vinh5905/blog-gitops/blob/ee24e97/environments/dev/release-values.yaml) ghim 5 image app và 3 image migration. |
| [Infra de1460f](https://github.com/Vinh5905/blog-infra/commit/de1460f) | Mốc tài liệu sau khi giới hạn ALB và gỡ webhook Ingress cũ. |

Trước PR #83, ghi nhận một control plane và hai worker Ready. Mỗi ASG min/desired/max là 1/1/2. Có 60 Pod Ready, 5 PVC Bound, RDS available. HPA Gateway dùng 1 replica, CPU 11% so với target 60%, tối đa 2 replica. HTTPS trả 200 cho trang chủ và 401 JSON cho API bài viết thiếu JWT. Sau merge, năm Rollout vẫn Healthy và giữ nguyên hash.

## 11.2–11.9 · Phiếu thực hành

| Bước | Thực hiện và lưu bằng chứng | Điều kiện đánh giá |
|---|---|---|
| 11.2 | [k6 qua HTTPS](https://github.com/Vinh5905/blog-gitops/blob/main/docs/k6-dev-baseline.md), 1 VU trong 30 giây, sau đó mới tăng tải nếu ổn định | Có mẫu cho cả ba API, checks 100%, lỗi đọc 0%, p95 từng API dưới 1 giây |
| 11.3 | Ghi cùng múi giờ cho HPA, Pod, sự kiện scheduler, ASG và node | Đối chiếu tăng replica → Pending vì thiếu capacity → scale-out → Ready → thu hồi. Nếu Pod vẫn vừa node, ghi chưa quan sát scale-out. |
| 11.4 | Theo [bàn giao source](https://github.com/Vinh5905/blog_app_microservices/blob/main/docs/NEXT-STEPS.md), nối SHA → CI → digest → PR GitOps → webhook → sync | Lưu Flyway, preview, AnalysisRun nếu có, Promote thủ công, selector active, Blue về 0 và HTTPS. Dừng trước Promote nếu Green lỗi. |
| 11.5 | Theo [Monitoring](https://github.com/Vinh5905/blog-gitops/blob/main/docs/monitoring-dev.md), chọn một request và đối chiếu Trace ID trong Loki và Tempo | Có metric, log, trace, thời điểm cảnh báo và khôi phục |
| 11.6 | [Bốn runbook 05–08](runbooks/README.md) | Ghi dữ liệu mới nhất có thể phục hồi, lúc gián đoạn và lúc chức năng dùng lại được. Tính RPO quan sát và RTO riêng, thiếu mốc thì ghi chưa đo. |
| 11.7 | [Cloudflare](cloudflare-security-dev.md), [Access](https://github.com/Vinh5905/blog-gitops/blob/main/docs/cloudflare-tunnel-dev.md), chi phí AWS | Lưu kết quả cho phép và từ chối, kỳ tính phí, đơn vị tiền và chi phí còn lại khi tắt |
| 11.8 | [Sơ đồ](../README.md), SHA, digest, log rút gọn, bảng số đo | Ghi ngày, nguồn, giới hạn và cách hoàn nguyên. Loại bỏ dữ liệu nhạy cảm. |
| 11.9 | Diễn tập theo thứ tự mở web, release, quan sát, rollback và phục hồi | Mỗi bước có người thực hiện và điểm dừng. Dùng bằng chứng DR có sẵn khi demo thay vì phá cluster. |

## Ghi nhận trong lúc thử

Dùng ba terminal có quyền đọc trên đúng context dev. Trước khi đo, kiểm tra `kubectl config current-context`. Trên control plane, context đã dùng là `kubernetes-admin@blogapp-dev`.

~~~bash
kubectl -n blogapp-dev get hpa api-gateway-server -w
kubectl -n blogapp-dev get pods -o wide -w
kubectl get nodes -L topology.kubernetes.io/zone -w
~~~

Ghi giờ, tên Pod, lý do FailedScheduling và activity ASG. CPU cao có thể làm HPA tăng replica. Scheduler xét requests và ràng buộc xếp lịch. Chỉ kết luận hai bộ điều khiển phối hợp khi có chuỗi sự kiện tương ứng. Không sửa replica hoặc selector bằng tay để tạo kết quả.

**Giới hạn** · Một control plane, một số service chỉ có một replica, volume EBS gắn AZ. Kết quả dev không chứng minh HA hay khả năng chịu tải production.
