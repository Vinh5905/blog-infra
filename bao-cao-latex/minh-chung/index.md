# BlogApp Dev · 21/12/2026

Chụp bằng Codex. Ảnh A04, A16 và A19 không hậu tố có sẵn, chưa rõ thời gian chụp. Dùng A04b và A16b cho chuỗi mới.

Blog-client · Backend CI #77 (50440417796) · 1d2a9531828c04a67885589e2a2eee7cdf2e0d36 → sha256:8bc7f3749b875a8f9bb781990241373cf4871d750987d266e24b2c3f6d1ab4c5 → GitOps PR #79 → d24f428. Rescan #83 thành công, #84 thất bại. B16–B18 cùng bộ 20261219T100317Z.

Ngoài các ảnh đã liệt kê, D và I còn thiếu tư liệu gốc. Xem blog-infra/docs/runbooks/05–08, blog-gitops/docs/troubleshooting/41-rds-truststore-init-restart-alias.md, slack-alerts.md và k6-dev-baseline.md. Không tái dựng terminal.

| Ảnh | Giờ UTC theo thứ tự ảnh | Nguồn và nội dung | Giới hạn |
|---|---|---|---|
| [A01](A/A01.png) | 04:15:58 | Source → Code → thư mục gốc |  |
| [A02](A/A02.png) · [A02b](A/A02b.png) | 04:11:56, 04:21:07 | Infra → Code → thư mục gốc |  |
| [A03](A/A03.png) | 04:11:56 | GitOps → Code → environments → dev |  |
| [A04](A/A04.png) · [A04b](../graphics/evidence/A04b.png) | có sẵn, 04:13:21 | [Actions](https://github.com/Vinh5905/blog_app_microservices/actions) → Backend CI → run đã publish → Summary |  |
| [A05](A/A05.png) · [A05b](A/A05b.png) | 04:15:06, 04:15:38 | Cùng run → job backend → bước Maven verify |  |
| [A06b](A/A06b.png) | 04:15:06 | Cùng run → frontend → test và build |  |
| [A07](../graphics/evidence/A07.png) | 04:15:06 | [SonarQube Cloud](https://sonarcloud.io/) → Projects → dự án tương ứng → Overview | Gateway Passed, coverage 85,7%. Thiếu tên nhánh trên Overview. blog-client chưa phân tích. |
| [A08](../graphics/evidence/A08.png) | 04:14:12 | Cùng run → Gitleaks secret gate → kết quả |  |
| [A09a](A/A09a.png) · [A09c](A/A09c.png) | 04:21:49, 04:15:38 | Cùng run → Trivy → Summary | Gate enforce có 0 blocking findings trong đoạn chụp. Chưa hiện bảng severity đầy đủ. |
| [A10a](A/A10a.png) · [A10c](A/A10c.png) | 04:13:51, 04:15:38 | Source → Actions → trivy-release-rescan.yml → run |  |
| [A11](../graphics/evidence/A11.png) | 04:15:06 | Run publish → job xuất bản → Summary |  |
| [A12](A/A12.png) | 04:14:12 | Run publish → bước ký và tạo chứng thực | Xem thêm A11 cho cosign. Chưa xác nhận SBOM và provenance riêng. |
| [A13](A/A13.png) | 04:15:20 | GitHub → Vinh5905 → Packages → image của module → Versions → phiên bản |  |
| [A14](../graphics/evidence/A14.png) | 04:13:51 | GitOps → Pull requests → Closed → PR cập nhật digest → Files changed |  |
| [A15](A/A15.png) | 04:15:20 | GitOps → Code → đúng commit của PR → environments/dev/release-values.yaml |  |
| [A16](A/A16.png) · [A16b](../graphics/evidence/A16b.png) | có sẵn, 04:23:13 | GitOps → Actions → run của PR → Summary |  |
| [A17](../graphics/evidence/A17.png) | 04:25:05 | GitOps → Settings → Webhooks → Recent Deliveries → push main | Push, HTTP 200, 19/12 lúc 16:30:24 theo giao diện. Không mở payload để xác nhận ref. |
| [A18a](A/A18a.png) · [A18b](A/A18b.png) | 04:18:58, 04:18:58 | GitOps → environments/dev/secrets.enc.yaml → đoạn ngắn |  |
| [A19](../graphics/evidence/A19.png) | có sẵn | Infra → Actions → terraform-validate.yml → run |  |
| [A20](A/A20.png) | 04:13:06 | Infra → Actions → checkov.yml → Summary | Có summary Checkov, thiếu phân tách soft fail. |
| [A21](../graphics/evidence/A21.png) | 04:13:06 | Infra → Actions → ansible.yml → Summary |  |
| [A22](../graphics/evidence/A22.png) | 04:13:06 | Infra → Actions → backup-tests.yml → Summary |  |
| [B01map](../graphics/evidence/B01map.png) | 04:18:50 | VPC → Your VPCs → VPC Dev → Resource map |  |
| [B02](B/B02.png) | 04:13:06 | VPC → Route tables → bảng của subnet private → Routes |  |
| [B03](B/B03.png) | 04:11:22 | EC2 → Load Balancers → ALB Dev → Listeners and rules |  |
| [B04](B/B04.png) · [B04rules](B/B04rules.png) | 04:11:22, 04:18:51 | EC2 → Security Groups → nhóm ALB → Inbound rules | Đã che địa chỉ nguồn. Danh sách có thể bị cắt. |
| [B05](B/B05.png) | 04:10:14 | Certificate Manager → Certificates → chứng chỉ gắn ALB |  |
| [B06](B/B06.png) | 04:10:14 | EC2 → Auto Scaling Groups → từng nhóm worker → Details | Hai ASG đang có desired 0. Cột AZ chưa hiện đủ. |
| [B07a](../graphics/evidence/B07a.png) · [B07b](B/B07b.png) | 04:21:29, 04:21:49 | ASG → Instance management → Lifecycle hooks |  |
| [B08a](B/B08a.png) · [B08b](B/B08b.png) | 04:21:29, 04:11:56 | EC2 → Launch Templates → template của ASG → Versions | Ảnh template 1a phiên bản 1. |
| [B09](B/B09.png) | 04:12:17 | EventBridge → Rules → rule launch worker → Targets |  |
| [B10a](B/B10a.png) · [B10b](B/B10b.png) · [B10c](B/B10c.png) · [B10d](../graphics/evidence/B10d.png) | 04:19:27, 04:15:47, 04:19:27, 04:18:51 | Systems Manager → Automation → Executions → lần join thành công → Steps | Bước 19 CompleteWorkerLaunch thành công. Nhánh AbandonWorkerLaunch Pending. |
| [B11](B/B11.png) | 04:10:54 | IAM → Identity providers → OIDC của Dev |  |
| [B12](B/B12.png) | 04:12:33 | IAM → Roles → role Autoscaler hoặc EBS CSI → Trust relationships |  |
| [B13](B/B13.png) | 04:14:28 | CloudFront → Distributions → bản ghi OIDC → General |  |
| [B14a](B/B14a.png) · [B14b](B/B14b.png) | 04:10:54, 04:10:54 | S3 → bucket state → các prefix bootstrap/foundation/cluster thực có |  |
| [B15](../graphics/evidence/B15.png) | 04:11:22 | S3 → bucket state → Show versions → chọn một key |  |
| [B16](../graphics/evidence/B16.png) | 04:11:56 | S3 → bucket backup Kubernetes → scheduled/etcd → một ID |  |
| [B17](../graphics/evidence/B17.png) | 04:11:56 | Cùng bucket → scheduled/recovery → cùng ID |  |
| [B18](../graphics/evidence/B18.png) | 04:11:56 | Cùng bucket → scheduled/markers → cùng ID |  |
| [B19](B/B19.png) | 04:11:22 | Cùng bucket → sops → một lần sao lưu |  |
| [B20](B/B20.png) · [B20b](B/B20b.png) | 04:10:54, 04:19:11 | Bucket backup → Management → Lifecycle rules |  |
| [B21](../graphics/evidence/B21.png) | 04:14:12 | CloudWatch → Alarms → lọc backup → chọn alarm → Graph |  |
| [B22a](B/B22a.png) · [B22b](B/B22b.png) | 04:11:22, 04:11:56 | EventBridge → Scheduler → Schedules → lịch giám sát → target Lambda |  |
| [B23](../graphics/evidence/B23.png) | 04:19:36 | RDS → Databases → instance Dev → Maintenance & backups |  |
| [C01](C/C01.png) | 04:19:38 | DNS → Records → lọc blogapp-dev và oidc |  |
| [C02a](C/C02a.png) · [C02b](C/C02b.png) | 04:10:54, 04:10:14 | SSL/TLS → Overview và Edge Certificates |  |
| [C03](../graphics/evidence/C03.png) | 04:10:14 | Security → Security rules → Custom rules |  |
| [C04a](C/C04a.png) · [C04b](../graphics/evidence/C04b.png) | 04:11:22, 04:15:38 | Security rules → Rate limiting rules → rule login |  |
| [C05](../graphics/evidence/C05.png) | 04:15:58 | Security → Events → lọc hostname và rule đã ghi nhận | OPTIONS /api/auth/login bị Block lúc 07:04:37 UTC ngày 19/12. |
| [C06](C/C06.png) | 04:09:10 | Zero Trust → Integrations → Identity providers |  |
| [C07](../graphics/evidence/C07.png) | 04:09:10 | Access controls → Applications |  |
| [C08](C/C08.png) | 04:11:22 | Applications → argocd-dev → Policies → policy Allow |  |
| [C09a](C/C09a.png) · [C09b](C/C09b.png) | 04:12:33, 04:13:06 | Cùng ứng dụng → Login methods và MFA |  |
| [C10](C/C10.png) | 04:19:37 | Networks → Connectors → Cloudflare Tunnels → blogapp-dev-dashboards → Published application routes |  |
| [F10](F/F10.png) | 04:28:07 | GitOps → platform/applications/dev/platform-cluster-autoscaler-dev.yml → tìm AWS_ROLE_ARN |  |
| [I05](I/I05.png) | 04:18:51 | EC2 → Auto Scaling Groups → nhóm tương ứng → Activity history | Lịch sử ASG do người dùng thay đổi capacity. Chưa đối chiếu được với lần thử autoscaling. |


## Dev đang chạy · 21/12/2026

Codex chụp AWS Singapore, Cloudflare, Argo, Kubernetes và Grafana. D04 do người dùng cung cấp. Không chạy thử tải hay phát hành. Nhãn worker-1 đến worker-3 thay cho hostname theo thứ tự F01. Địa chỉ nội bộ đã được che trước khi xuất ảnh.

H10–H12 ghi nhận cùng trace `59938ab21bcb27b8da78f8ca1408ec80` lúc 09:07:10 UTC ngày 19/12/2026. Đây là GET 401 trong lịch sử. H04 là phép kiểm tra riêng ngày 21/12. I04 ghi nhận khi vừa bật Dev, không xác nhận một chu kỳ autoscaling.

| Ảnh | UTC ngày chụp | Nội dung | Kết quả và giới hạn |
|---|---|---|---|
| [C11](../graphics/evidence/C11.png) | 04:51:06 | Insights & Logs → Access logs → lọc ứng dụng | 3 Allowed cho Argo CD, Grafana và Rollouts. 0 Blocked trong 24 giờ. |
| [D04](../graphics/evidence/D04.png) | Ảnh người dùng, chưa rõ UTC | Slack → #blogapp-dev-alerts → tìm PostService → FIRING | Ảnh người dùng. FIRING PostService, không thấy giờ bắt đầu của PostService. |
| [E01](E/E01.png) | 04:51:06 | EC2 → Instances → lọc Dev | 5 EC2 Running, gồm automation, control plane và 3 worker. |
| [E02](../graphics/evidence/E02.png) | 04:51:06 | EC2 → Target Groups → nhóm gắn với listener → Targets | Traefik 30080, 3 Healthy ở 2 AZ. |
| [E03a](E/E03a.png) · [E03b](E/E03b.png) | 04:40:23, 04:40:51 | RDS → Databases → instance Dev → Configuration | MySQL Available, db.t4g.micro, Multi-AZ No. |
| [E04](../graphics/evidence/E04.png) | 04:40:23 | Cloudflare → Zero Trust → Networks → Connectors → Tunnels | Healthy, 1 replica, 4 ứng dụng. |
| [E05](E/E05.png) | 04:50:46 | Cửa sổ riêng tư → [Argo CD](https://argocd-dev.todicode.tech) → Access | Phiên riêng chưa có cookie chuyển sang Google cho Cloudflare Access. |
| [E06](E/E06.png) | 04:50:31 | Sau Google → bước xác minh Access nếu xuất hiện | Màn hình MFA ở phiên khác, chỉ lấy yêu cầu xác minh. |
| [F01](F/F01.png) | 04:45:08 | `kubectl get nodes -o wide` | 1 control plane và 3 worker Ready. Đã thay hostname bằng nhãn thống nhất và che IP. |
| [F02](F/F02.png) | 04:48:06 | `kubectl -n kube-system get pods -o wide` | Bảng rút gọn từ kubectl get pods -o wide. |
| [F03](F/F03.png) | 04:45:19 | `kubectl get namespaces` |  |
| [F04](F/F04.png) | 04:45:34 | `kubectl -n blogapp-dev get pods -o wide` |  |
| [F05](../graphics/evidence/F05.png) | 04:45:34 | `kubectl -n blogapp-dev get ingress,svc` |  |
| [F06](F/F06.png) | 04:45:34 | `kubectl -n blogapp-dev get endpointslices` | Đã che IP đích. |
| [F07](../graphics/evidence/F07.png) | 04:45:34 | `kubectl -n blogapp-dev get hpa` |  |
| [F08](F/F08.png) | 04:45:35 | `kubectl get deploy -A ` |  |
| [F09](F/F09.png) | 04:45:54 | `kubectl -n kube-system get deploy -o custom-columns=NAME:.metadata.name,SA:.spec.template.spec.serviceAccountName` |  |
| [F11](F/F11.png) | 04:45:54 | `systemctl list-timers --all` |  |
| [F12](../graphics/evidence/F12.png) | 04:48:07 | `kubectl get pvc -A` |  |
| [F13](F/F13.png) | 04:45:55 | `kubectl -n cloudflare-tunnel get deploy,pods` |  |
| [F14](F/F14.png) | 04:51:34 | `kubectl -n argocd get applications.argoproj.io` | 16 Synced, trong đó 15 Healthy và 1 Progressing. |
| [F15](F/F15.png) | 04:45:55 | `kubectl -n argocd get deploy argocd-repo-server -o 'custom-columns=NAME:.metadata.name,CONTAINERS:.spec.template.spec.containers[*].name'` |  |
| [F16](../graphics/evidence/F16.png) | 04:45:56 | `kubectl -n blogapp-dev get rollouts.argoproj.io` |  |
| [F17](F/F17.png) | 04:45:56 | `kubectl -n blogapp-dev get analysisruns.argoproj.io` |  |
| [F18](F/F18.png) | 04:45:56 | `kubectl -n blogapp-dev get jobs` |  |
| [F19](F/F19.png) | 04:51:28 | `kubectl -n monitoring get pods` | monitoring-alloy-w2pw6 Pending 0/2. Xem I04. |
| [G01a](G/G01a.png) · [G01b](G/G01b.png) · [G01c](G/G01c.png) | 04:39:51, 04:39:51, 04:40:23 | Applications → danh sách → bỏ lọc | Hai trang, 16 ứng dụng. Alloy Progressing. |
| [G02](../graphics/evidence/G02.png) | 04:40:40 | Application gốc → Resource tree | Một phần cây platform-root-dev. |
| [G03a](G/G03a.png) · [G03b](../graphics/evidence/G03b.png) | 04:40:41, 04:46:49 | blogapp-dev → Summary → History and Rollback | main 14a8209. Lần sync gần nhất e550af6. Lịch sử có d24f428 của PR #79. |
| [G04a](G/G04a.png) · [G04b](G/G04b.png) · [G04c](G/G04c.png) | 04:49:56, 04:49:56, 04:47:21 | Application tự động và một Application thủ công → Details → Sync Policy | platform-root-dev tự động, blogapp-dev-config thủ công. |
| [G05](../graphics/evidence/G05.png) | 04:47:21 | Application dùng CMP → Summary và kết quả sync | kubectl hiển thị blogapp-helm-sops-v1 Synced và Healthy. |
| [G06a](G/G06a.png) · [G06b](../graphics/evidence/G06b.png) | 04:46:23, 04:47:21 | blogapp-dev → Sync history → kết quả lần phát hành | Ba Job PreSync đã hoàn tất. Không thấy giá trị sync-wave trong ba Job. |
| [G07a](../graphics/evidence/G07a.png) · [G07b](G/G07b.png) | 04:40:23, 04:46:12 | Rollouts → workload → Overview | blog-client revision 3 stable và active, hash 57cd9fd645. |
| [G08](../graphics/evidence/G08.png) | 04:46:38 | Workload → AnalysisRun → Measurements | Không có AnalysisRun của blog-client trong danh sách. Dùng Gateway revision 2, metric revision-scrape-ready thành công 3 lần qua kubectl. |
| [G09a](G/G09a.png) · [G09b](../graphics/evidence/G09b.png) | 04:39:51, 04:46:12 | Workload → revision trước → trạng thái sau chuyển phiên bản | ReplicaSet cũ 0 pod. Không thực hiện Promote. |
| [H04](../graphics/evidence/H04.png) | 04:50:04 | Cửa sổ riêng tư → API yêu cầu JWT → kết quả thiếu đăng nhập | GET chỉ đọc bằng curl qua SSM, không JWT, HTTP 401. |
| [H06](../graphics/evidence/H06.png) | 04:44:49 | Grafana → Dashboards → BlogApp / Dev Overview | 7 ngày. Khoảng 15 phút đầu không có mẫu HTTP. |
| [H07a](H/H07a.png) · [H07b](../graphics/evidence/H07b.png) | 04:44:26, 04:48:07 | Dashboards → tìm Gateway HPA | Ảnh a trong 30 phút và b trong 7 ngày. Không tạo tải. |
| [H08](../graphics/evidence/H08.png) | 04:42:54 | Explore → Prometheus → chạy truy vấn up | max by (job,pod) của up, cả bốn Java service đều 1. |
| [H09](H/H09.png) | 04:47:11 | Prometheus nội bộ nếu có quyền → Status → Targets | API targets nội bộ Prometheus qua Kubernetes, 4 đích PodMonitor up. |
| [H10](H/H10.png) | 04:46:21 | Grafana → Explore → Loki → lọc gateway bằng truy vấn dưới đây | Log lịch sử 19/12, GET, đường dẫn đọc từ span H11. |
| [H11](H/H11.png) | 04:44:49 | Từ H10 → View trace hoặc Explore → Tempo → truy vấn Trace ID | GET /api/post/getAllPosts trả 401, 2 dịch vụ, 3 span, 62,81 ms. |
| [H12](../graphics/evidence/H12.png) | 04:46:21 | Tempo → Related logs hoặc Split → Loki cạnh Tempo | Related logs trong Split, cùng trace ID. |
| [H13](H/H13.png) | 04:42:23 | Grafana → Dashboards → Kubernetes → Compute Resources → Namespace | Namespace blogapp-dev. CPU limits không có dữ liệu. |
| [H14](H/H14.png) | 04:42:54 | Prometheus nội bộ → Alerts hoặc Grafana → Explore → Prometheus → ALERTS | ALERTS nhóm theo tên, trạng thái, mức độ và namespace. Không phải cặp Slack D04–D05. |
| [I04](I/I04.png) | 04:47:11 | SSM → kubectl get events -A --field-selector reason=FailedScheduling | FailedScheduling thật của Alloy. Một node thiếu memory, ba node không khớp NodeAffinity. Không ghép với I05 cũ. |
