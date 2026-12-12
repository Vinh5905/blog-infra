# Tiến độ dev và điểm tiếp tục

## Nghiệm thu ngày 12/12/2026

| Phạm vi | Kết quả quan sát | Bằng chứng |
|---|---|---|
| Release | Năm workload và ba migration theo digest từ source `e947c8b`. Green của bốn Java service đạt. Đã thử PostService abort rồi revert. | [CI](https://github.com/Vinh5905/blog_app_microservices/actions/runs/48857934698) · [Analysis](https://github.com/Vinh5905/blog-gitops/blob/main/docs/bluegreen-analysis.md) |
| Quan sát | Prometheus, Grafana, Loki, Tempo, Alloy. Đã tìm trace từ log và tra log theo trace. Mất scrape PostService đã kích hoạt Slack rồi gửi RESOLVED. | [Monitoring](https://github.com/Vinh5905/blog-gitops/blob/main/docs/monitoring-dev.md) · [Alert](https://github.com/Vinh5905/blog-gitops/blob/main/docs/metrics-alert-drill.md) |
| Scale pod | Gateway 1–2 replica, CPU mục tiêu 60%. Khi promote dưới tải 10 VU trong 15 phút, k6 ghi nhận 0/24.257 HTTP lỗi. | [HPA](https://github.com/Vinh5905/blog-gitops/blob/main/docs/gateway-hpa-bluegreen.md) |
| Scale worker | Terraform PR #15 thêm discovery, #16 cấp role. GitOps #50 cài controller, #51 bật scale-in. Đã thử 2 → 3 → 2 worker, HTTPS sau thu hồi đạt. | [Hai ASG](worker-pools-per-az.md) · [Nghiệm thu](https://github.com/Vinh5905/blog-gitops/blob/main/docs/cluster-autoscaler.md) |
| Phục hồi | Lần preflight RDS ghi nhận automated backup bật, retention một ngày, snapshot available. Cần kiểm lại cửa sổ phục hồi trước khi thử. | [Preflight](https://github.com/Vinh5905/blog-gitops/blob/main/docs/bluegreen-analysis.md) · [Runbook](04-nghiem-thu-va-van-hanh.md) |

**Giới hạn.** HPA và scale-out worker được kiểm riêng. Chưa xác nhận cả chuỗi từ tải HTTPS đến cấp node trong một lần thử, chưa đo failover toàn AZ hay RPO/RTO. SHA trên là mốc source, không phải giá trị để điền vào worker_bootstrap_commit.

## Cách đọc phần lịch sử

Các mốc tháng 11 và đầu tháng 12 dưới đây lưu thông tin lúc triển khai. Dùng bảng trên để xác định phần đã hoàn thành. Tra lại ID, revision và trạng thái nguồn trước khi chạy lệnh.

## Cập nhật monitoring/observability ngày 03/12/2026

- Metrics nền và ứng dụng đã triển khai: Prometheus/Grafana/Alertmanager, exporters, ba PVC gp3 và PodMonitor cho gateway/ba backend. Trước tắt, bốn target up=1.
- Dashboard BlogApp sáu panel đã export JSON và provision qua GitOps; ba rule mất metrics/5xx/p95 đã nạp health=ok.
- Slack receiver đã triển khai và nghiệm thu test tạm Alertmanager -> Slack: user xác nhận FIRING và RESOLVED, counterattempts/completed0->2, failed0, testalert không còn active. Chưa thay nghiệm thu logic ba rule bằng lỗi thực tế.
- Còn logging Alloy/Loki, Java agent/Alloy/Tempo tracing, log-trace correlation; kiểm nhãn service/environment/release và active/preview, external probe, rà routing alert hạ tầng và lưu bằng chứng nghiệm thu.
- Dev đã bật lại tối03/12 và hồi phục đầy đủ, dữ liệu/Secret được giữ. Thứ tự tiếp tục và snapshot nằm trong [kế hoạch hoàn thiện](ke-hoach-hoan-thien-dev.md), [trạng thái bật/tắt](dev-power-state.md) và [nhật ký monitoring](https://github.com/Vinh5905/blog-gitops/blob/main/docs/monitoring-dev.md).

## Snapshot kế hoạch 18/11/2026 (lịch sử)


Cập nhật kế hoạch và điểm tiếp tục ngày **18/11/2026**. Đã đối chiếu checkout hiện tại và bằng chứng trong chat, gồm lượt CI main `44146759589` publish ứng dụng/migration thành công. Lần cập nhật tài liệu này chưa gọi AWS API hoặc Kubernetes để xác nhận lại tài nguyên đang chạy.

Snapshot ngày 13/11/2026 từng đối chiếu infra `2f37d8d` và GitOps `9c4c148`. Các bảng bootstrap và giá trị máy/IP bên dưới giữ bằng chứng lịch sử của snapshot đó. Đọc phần cập nhật 18/11 và [kế hoạch hoàn thiện dev](ke-hoach-hoan-thien-dev.md) để tiếp tục theo hiện trạng đã nhận.

## Cách đọc trạng thái

- **Có code** nghĩa là file đã tồn tại trong checkout.
- **Đã nhận bằng chứng** nghĩa là người vận hành đã gửi output/ảnh phù hợp trong chat. Không suy ra mọi tài nguyên vẫn đang bật hôm nay.
- **Còn chờ** nghĩa là chưa có implementation hoặc chưa nhận được kết quả kiểm chứng tương ứng.

Các chương 01–04 tiếp tục là hướng dẫn thiết kế. Khi chúng khác implementation, đọc file code được dẫn dưới đây và tạo plan/render mới trước khi thao tác. Phần audit source app ngày 18/10 giữ ngữ cảnh lịch sử.

## Repo thực tế

| Repo | Trách nhiệm và trạng thái |
|---|---|
| [blog-infra](https://github.com/Vinh5905/blog-infra) | Terraform, Ansible, worker lifecycle và bootstrap Argo CD/CMP. Code hiện tới playbook 50. |
| [blog-gitops](https://github.com/Vinh5905/blog-gitops) | Có projects/root/platform Applications, CMP smoke config và chart khung. Cần config RDS thật, migration Jobs và năm workload. |
| `blog_app_microservices` | CI đã kiểm thử/scan/publish ứng dụng và Flyway. Metrics gateway, quyền scrape, log JSON/trace ID và Java agent cần xử lý ở chặng observability. |

Tên `blogapp-infra` và `blogapp-gitops` trong tài liệu cũ là tên dự kiến. Workspace thực tế dùng `blog-infra` và `blog-gitops`.

## Đã làm và đã nhận kết quả

| Phần | Code chính | Bằng chứng đã nhận / giới hạn |
|---|---|---|
| State Terraform | `bootstrap/state/` | S3/KMS, versioning và remote state bootstrap đã apply; foundation và cluster có state riêng. |
| Network/IAM/DB | `terraform/environments/dev/foundation/` | Đã gửi output VPC, subnets, NAT, SG, IAM, RDS, ALB và API NLB private. |
| DNS/TLS/OIDC public | `foundation/api-dns.tf`, `app-certificate.tf`, `oidc*.tf` | DNS API trả IP private, issuer public qua S3 private + CloudFront, publish hai tài liệu và so khớp thành công. |
| Máy cluster | `terraform/environments/dev/cluster/` | Automation/control plane SSM Online; ASG đã được scale để kiểm thử. Số worker thay đổi theo phiên vận hành. |
| OS/runtime | [10-os-runtime.yml](../ansible/playbooks/10-os-runtime.yml) | Swap/kernel/containerd/CRI và các gói Kubernetes đã kiểm tra. |
| Init control plane | [20-control-plane.yml](../ansible/playbooks/20-control-plane.yml) | API ready, cấu hình encryption/audit đã dùng; chạy lại có guards và tái sử dụng khóa. |
| Publish OIDC | [25-oidc-documents.yml](../ansible/playbooks/25-oidc-documents.yml) | Đọc từ API trên control plane, kiểm tra rồi ghi/upload trên automation bằng role automation; URL public khớp. |
| Network/CCM | [30-network-ccm.yml](../ansible/playbooks/30-network-ccm.yml) | Calico healthy, control plane Ready, CCM có leader Lease, providerID và bỏ cloud taint. |
| Worker join | [40-worker-join.yml](../ansible/playbooks/40-worker-join.yml), [41-bootstrap-worker.yml](../ansible/playbooks/41-bootstrap-worker.yml) | Worker Ready, đúng IP/zone/providerID; gọi API NLB private. Đã thử giao tiếp Pod qua node khác. |
| Launch tự động | `cluster/worker-launch*.tf`, `cluster/ssm/` | EventBridge → SSM Automation → SendCommand trên automation → Ansible; worker đã tự join và vào InService. |
| Cảnh báo launch | `worker-launch-alerts.tf`, `worker-launch-pause.tf` | Đã nhận email lỗi; đã kiểm nhánh bootstrap exit lỗi và thử đường alarm gọi pause. Cần kiểm tra Launch có đang suspended khi mở lại môi trường. |
| Graceful termination | `worker-termination*.tf`, [45-node-termination-handler.yml](../ansible/playbooks/45-node-termination-handler.yml) | Log NTH đã nhận event, heartbeat, cordon/drain/evict probe và hoàn tất hook. |
| Workload identity | `foundation/ccm-iam.tf`, `cluster/worker-termination-iam.tf` | CCM/NTH dùng OIDC role; probe bằng default ServiceAccount nhận AccessDenied như kỳ vọng. |
| Kubelet TLS | `kubeadm-init-yml.j2`, output OpenSSL trong chat | Control plane 10.10.10.15 vượt qua CA/IP verification. Chưa có kết quả tương ứng cho worker cuối cùng. |
| Argo CD cơ bản | [50-argocd.yml](../ansible/playbooks/50-argocd.yml), [argocd-values.yml](../ansible/files/argocd-values.yml) | Render qua, cài qua; ảnh cho thấy các Pod lâu dài 1/1 Running trên worker, Service ClusterIP. Người vận hành đăng nhập UI và kết nối blog-gitops Successful. |

Redis secret-init `Completed` là Job đã kết thúc. Việc repo báo Successful xác nhận đường đọc Git; chưa chứng minh đã có Application sync hoặc deployment BlogApp.

## Giá trị cần tra lại khi mở phiên mới

| Mục | Giá trị ghi nhận |
|---|---|
| Account / region | `947856326077` / `ap-southeast-1` |
| Cluster | `blogapp-dev`, kubeadm trên EC2 |
| Pod CIDR / Service CIDR | `172.20.0.0/16` / `172.30.0.0/16` |
| Kubernetes | `v1.36.6`, package `1.36.6-1.1` |
| Runtime | containerd `2.2.1-0ubuntu1~24.04.4`, runc `1.3.4-0ubuntu1~24.04.1` |
| Ansible / collection | ansible-core `2.20.11`, amazon.aws `11.4.0` |
| Calico / CCM | `v3.33.0` / `v1.36.2` |
| Helm / Argo chart / Argo app | `v4.3.1` / `10.17.1` / `v3.6.1` |
| NTH chart / app | `0.27.6` / `v1.25.6` |
| Kube API | `api.dev.blogapp.todicode.tech:6443`, API NLB internal |
| OIDC issuer | `https://oidc.dev.blogapp.todicode.tech` |
| Worker ASG ghi nhận | `blogapp-dev-workers-a12a4633e335c7b4578d7b00af` |
| Control plane ghi nhận | `i-0d771914a601b65ce`, `10.10.10.15` |
| Automation ghi nhận | `i-0927cd65cc13302d8`; ưu tiên lấy output Terraform hiện tại |
| Worker trong ảnh cài Argo cuối | Node `ip-10-10-11-148.ap-southeast-1.compute.internal`; IP thay đổi khi ASG tạo máy khác |
| Service Argo trong ảnh | `argocd-server.argocd`, ClusterIP `172.30.144.70`; tra lại sau khi tạo lại Service |

Không đưa credentials, tfstate, saved plan, kubeconfig, private key hay JWT vào trang tiến độ.

## Các quyết định implementation quan trọng

- Thiết kế ban đầu dùng một ASG. Từ PR #11 dùng [hai ASG theo AZ](worker-pools-per-az.md). Trong chế độ dev hoạt động, mỗi nhóm min 1/max 2, Terraform bỏ qua thay đổi desired và Autoscaler điều chỉnh theo nhu cầu.
- Launch hook chờ 900 giây, mặc định ABANDON. Chờ SSM Online tối đa 300 giây. Nhánh SSM readiness lỗi và bootstrap Failed có exit code lỗi xử lý ABANDON; những lỗi khác có thể dừng runbook và chờ hook hết hạn.
- Lock DynamoDB dùng instance ID + hash lifecycle token, owner AutomationExecutionId, TTL 72 giờ. TTL không phải thao tác giải phóng lock tức thời.
- Run Command chạy trên automation host, input là WorkerInstanceId. Script lấy Ansible từ full Git SHA trong `worker_bootstrap_commit`; pull main không tự thay SHA đã pin trong SSM document.
- SSM command dùng `/home/ssm-user/blogapp-ops/.venv` và checkout `/home/ssm-user/blogapp-ops/blog-infra`. User data tạo venv tại `/opt/blogapp-ops/.venv`; lần tạo automation host mới còn cần chuẩn bị đúng checkout/venv/dependencies theo Command document.
- Alarm đếm `AWS/Events MatchedEvents` của failure rule, Sum ≥ 3 trong 900 giây, evaluation periods 1. Rule bắt Failed/TimedOut; đếm event match, không khẳng định là số EC2 duy nhất.
- Alarm ALARM gọi runbook suspend tiến trình Launch. Alarm về OK không tự resume Launch.
- Termination hook 300 giây, mặc định CONTINUE. NTH poll SQS, heartbeat 30 giây tối đa 600 giây; hook hết hạn vẫn có thể cho EC2 terminate khi drain chưa xong.
- SQS chính giữ message 1 ngày, DLQ giữ 4 ngày, maxReceiveCount 5.
- Playbook 50 mặc định chỉ đọc/render trên automation host. `-e argocd_install=true` bật block kiểm worker → copy Helm/values → Helm upgrade trên control plane bằng admin.conf. Lần gọi upgrade thực hiện thao tác release, có thể tăng revision dù values giữ nguyên.
- Playbook 50 tái sử dụng Helm mà playbook 45 chuẩn bị trên automation host. Nó dùng async 1200 giây/poll 15 giây cho lệnh Helm chờ 10 phút.
- Code RDS có `backup_retention_period = 1`, private, master password do Secrets Manager quản. Đã nhận kết quả kết nối ba DB và sáu user runtime/migrator ở phiên sau; schema migration trên RDS và restore còn cần kiểm chứng.
- Argo UI từng mở bằng SSM tunnel từ Mac qua control plane tới Service port 443, local port 8443. Cert mặc định tự ký; đã hướng dẫn lấy public cert qua kênh quản trị để xác minh/tin cậy. Chưa có xác nhận cuối về xử lý cảnh báo trình duyệt hoặc đổi/xóa mật khẩu khởi tạo.
- Repo GitOps được thêm bằng UI và public HTTPS. Cấu hình kết nối đang nằm trong cluster, chưa được ghi thành bootstrap manifest trong Git.

## Cập nhật bằng chứng sau snapshot 13/11

| Phần | Bằng chứng đã nhận | Phạm vi còn chờ |
| --- | --- | --- |
| Argo projects/root | Namespace Application Synced/Healthy, tracking ID cho biết root quản lý child | Kiểm trạng thái lại trước release thật |
| CMP/SOPS | Repo-server 2/2, decrypt OK, config Application Synced/Healthy, smoke Secret đúng; bài thiếu key/ciphertext/chart lỗi đã được chạy | Backup/restore key và config thật cho app |
| EBS CSI | OIDC role đúng, controller 2/2, node plugin Ready, PVC gp3 Bound | Giữ bằng chứng I/O/reschedule đúng AZ khi nghiệm thu storage |
| Metrics Server | kubectl top trả CPU/RAM, HPA Gateway nhận CPU | Kiểm lại khi worker mới gia nhập |
| Traefik/Rollouts | Traefik 2/2, NodePort 30080; Rollouts controller 2/2 và CRD tồn tại | Đường HTTPS app, R1/R2 và preview/analysis/promote/abort |
| DB users | `OK` cho ba cặp runtime/migrator ở userdb/postdb/commentdb | Migration Job và startup app trên RDS |
| CI source | Main SHA `1944bd2d79ac998eb4a4491889d611916b665190`, run `44146759589` thành công cả publish app và migration | Chọn candidate/release, pull từ cluster và chạy trên dev |

Các kết quả này xác nhận từng bước đã chạy trong phiên tương ứng. Chưa đánh dấu nghiệm thu dev toàn bộ. [Lượt CI đã xác nhận](https://github.com/Vinh5905/blog_app_microservices/actions/runs/44146759589).

## Điểm tiếp tục sau PR #16 và GitOps #51

1. Đối chiếu danh tính AWS, region, trạng thái nguồn và cửa sổ phục hồi RDS hiện có. Các instance trong [nhật ký vận hành](dev-power-state.md) có thể đã đổi.
2. Lập phương án thử khôi phục RDS vào đích mới, kiểm dữ liệu và Flyway. Ghi giờ UTC, chi phí và dọn tài nguyên thử sau khi xác minh. Không trỏ app dev sang bản thử.
3. Lập bài thử riêng cho etcd, PKI, khóa mã hóa, Terraform state và SOPS. Ghi kết quả từng lớp theo [checklist](04-nghiem-thu-va-van-hanh.md).
4. Sau DR, hoàn thiện auto-sync theo Application, webhook, polling và self-heal. Triển khai Access/Tunnel cho Argo CD, Grafana và Rollouts, rồi bảo vệ hostname ứng dụng bằng Cloudflare.
5. Nghiệm thu liên hoàn và diễn tập demo theo [kế hoạch chính thức](ke-hoach-hoan-thien-dev.md). Dashboard qua domain riêng và Cloudflare Security vẫn đang ở trạng thái kế hoạch.

## Bản đồ đọc code

- Terraform nền và outputs trong `terraform/environments/dev/foundation/`.
- Compute, launch/termination, alert/pause trong `terraform/environments/dev/cluster/`.
- SSM Automation và Run Command templates trong `cluster/ssm/`.
- Playbooks `10 → 20 → 25 → 30 → 40/41 → 45 → 50` trong `ansible/playbooks/`; thứ tự tạo tài nguyên IAM/OIDC vẫn theo phụ thuộc thực tế.
- Inventory động, group_vars và host_vars/localhost trong `ansible/inventories/dev/`.
- [Runbook automation](runbooks/01-automation-host.md) và [publish OIDC](runbooks/02-oidc-public-documents.md).
- [Hình ASG launch](images/dev/asg/1.png), [alert/pause](images/dev/asg/2.png), [termination](images/dev/asg/3.png).
