# Kế hoạch tiếp tục và nghiệm thu môi trường dev

**16/12/2026 · [EBS Grafana 1b → 1a](runbooks/06-ebs-grafana-cross-az.md).** Đạt checksum, SQLite và cleanup. Chưa thử cutover.

**16/12/2026 · [DR control plane Level 2](runbooks/07-control-plane-dr.md).** Đã thay máy trên dev, kiểm tra hai marker, 59/59 Pod Ready, smoke HTTPS và hai Terraform plan sạch. Cloudflared còn Missing từ trước. Đã kiểm chứng backup mới `20261216T034856Z` và xóa bộ rollback EC2/EBS/snapshot. Tiếp theo tự động hóa lịch và đo RPO/RTO.

**16/12/2026.** [PITR và phục hồi chọn lọc](runbooks/05-rds-pitr-selective-recovery.md) đạt trên dev mới.

Cập nhật ưu tiên ngày 12/12/2026; phần baseline 18/11 được giữ làm lịch sử. Đây là lộ trình điều phối các bước còn lại cho `blogapp-dev`, kết hợp kế hoạch gốc D0–D12 với Checkov, webhook/auto-sync Argo CD và Alloy dùng chung cho log/trace.

Các chương Terraform, Ansible, GitOps và vận hành cung cấp chi tiết kỹ thuật. File này xác định thứ tự hướng dẫn tiếp theo. [GitOps](03-gitops-dev.md), [nghiệm thu và vận hành](04-nghiem-thu-va-van-hanh.md), [bổ sung Checkov/webhook/Alloy](https://github.com/Vinh5905/blog-gitops/blob/main/docs/ke-hoach-dev-checkov-argocd-webhook.md).

## Kế hoạch chính thức còn lại của dev · 12/12/2026

[HPA Gateway](https://github.com/Vinh5905/blog-gitops/blob/main/docs/gateway-hpa-bluegreen.md) và [Cluster Autoscaler](https://github.com/Vinh5905/blog-gitops/blob/main/docs/cluster-autoscaler.md) đã có kết quả riêng. PR #15 và #16 đã đưa discovery và IAM vào Terraform. Không cần cài lại controller theo các mục lịch sử.

**Để chốt dev, cần nghiệm thu cả năm chặng dưới đây.** Chặng 2–4 thuộc phạm vi chính thức. Bảng A–J và các nhật ký phía sau giữ lại lịch sử triển khai. Khi thứ tự khác nhau, dùng bảng này và [checklist vận hành](04-nghiem-thu-va-van-hanh.md).

| Thứ tự | Chặng | Trạng thái | Điều kiện chuyển bước |
|---|---|---|---|
| 1 | Backup & Disaster Recovery | RDS PITR đạt, đã backup thủ công Kubernetes và SOPS. [Phạm vi còn mở](tien-do-dev.md) | Khôi phục trên đích riêng, đối chiếu dữ liệu và ghi RPO/RTO |
| 2 | GitOps Automation | 11 tự động, 4 thủ công. [Đã kiểm chứng webhook, self-heal và prune](tien-do-dev.md) | Đã quan sát polling, bỏ qua thử mất webhook theo phạm vi đã thống nhất |
| 3 | Dashboard Access & Zero Trust | Argo CD và Grafana dùng đường nội bộ | Ba dashboard qua Access, kiểm được cả quyền cho phép lẫn từ chối |
| 4 | Cloudflare Security | [Nghiệm thu dev ngày 19/12/2026](cloudflare-security-dev.md) | HTTPS, WAF, giới hạn tốc độ, chính sách bot/DDoS và kiểm soát origin có bằng chứng |
| 5 | Final Acceptance | Đã có các bài thử riêng | Có kịch bản liên hoàn, kết quả phục hồi và hồ sơ demo |

### 1. Backup & Disaster Recovery

Kiểm lại cửa sổ PITR và chi phí trước khi tạo đích tạm. Phục hồi RDS riêng, kiểm dữ liệu mốc và Flyway. Thử riêng etcd cùng PKI, cấu hình mã hóa, Terraform state, khóa SOPS và quyền đọc repo. Dùng [phiếu nghiệm thu](04-nghiem-thu-va-van-hanh.md) để ghi thời điểm, kết quả và dọn tài nguyên thử.

### 2. GitOps Automation

- **GitOps** lập bảng chính sách cho root, app, config và từng platform Application. Kiểm tra cấu hình đang chạy so với Git. Giữ ngoại lệ thủ công có lý do, đặc biệt với secret, PVC và nâng cấp chart. Giữ promote Green thủ công.
- **Infra và GitHub** kiểm tra endpoint HTTPS chính xác `/api/webhook`, secret dùng chung và delivery cho push vào main. Ghi SHA trước/sau, delivery ID, thời điểm refresh, sync và kết quả. Với chart Helm ngoài repo, lưu cả revision root, version chart và trạng thái resource đích.
- Thử polling riêng khi không có delivery trong cửa sổ thử đã kiểm soát. Thử self-heal bằng annotation vô hại trên tài nguyên thử được Git quản lý. Đánh giá prune bằng diff và tài nguyên thử riêng. Không cần bật prune hàng loạt để đạt.
- Nếu tự đồng bộ gây thay đổi ngoài dự kiến, dừng thử và hoàn nguyên chính sách qua Git. Kiểm tra lại resource thật, replica do HPA quản lý và selector do Rollouts quản lý.

### 3. Dashboard Access & Zero Trust

**Đường quản trị dự kiến:** người vận hành → Cloudflare Access → xác thực danh tính và MFA → Tunnel → cloudflared trong cluster → Service nội bộ. Giữ SSM và port-forward làm đường dự phòng. Trước khi tạo DNS, xác nhận quyền quản lý zone, chứng chỉ phủ từng hostname nhiều cấp, gói dịch vụ và chi phí.

| Hostname dự kiến, chưa công bố | Công việc | Tiêu chí đạt |
|---|---|---|
| `argocd.dev.todicode.tech` | Nối Service hiện có, giữ RBAC Argo CD | Đúng nhóm xem được Application, tài khoản chỉ xem không được sync |
| `grafana.dev.todicode.tech` | Nối Grafana nội bộ và kiểm tra quyền Viewer | Xem được Overview, HPA và dữ liệu theo quyền đã cấp |
| `rollouts.dev.todicode.tech` | Kiểm kê dashboard riêng với controller, triển khai nếu thiếu, giới hạn quyền ServiceAccount | Xem được revision và AnalysisRun, người chỉ xem không được promote hay abort |

**GitOps** quản lý deployment, service và cấu hình không nhạy cảm. **Infra** ghi chủ sở hữu DNS, Tunnel và Access, chính sách đăng nhập Google hoặc IdP được chọn và MFA. Không commit token, cookie hay khóa. Giữ Prometheus và Alertmanager nội bộ. Kiểm tra phiên chưa đăng nhập, danh tính ngoài nhóm, tài khoản đúng quyền và phiên đã thu hồi. Nếu có đường truy cập bỏ qua Access, ngừng công bố route đó và dùng SSM.

### 4. Cloudflare Security

Ứng dụng công khai dùng `blogapp-dev.todicode.tech`. Argo CD dùng polling. Ingress webhook cũ đã gỡ theo PR #31.

1. Ghi cấu hình DNS, TLS và origin trước đổi. Xác nhận HTTPS đến origin, chứng chỉ, health check và cách hoàn nguyên trước khi bật proxy.
2. Chọn WAF, giới hạn tốc độ đăng nhập/API, chính sách bot và mức bảo vệ DDoS theo gói thực tế. Ghi phạm vi, ngưỡng dựa trên baseline, hành động, sự kiện quan sát và chi phí. Turnstile chỉ là lựa chọn bổ sung nếu cần thay đổi giao diện.
3. Xác minh truy cập trực tiếp origin từ nguồn ngoài phạm vi cho phép bị từ chối. Kiểm HTTPS, đăng nhập, tạo/đọc/xóa, JWT và ownership qua proxy. Đối chiếu một ca bị chặn có kiểm soát với sự kiện tương ứng. Không tạo tải DDoS.
4. Nếu triển khai lại webhook đã xác thực, kiểm lại GitHub delivery sau thay đổi. Không áp challenge tương tác lên webhook, không miễn trừ toàn bộ /api. Nếu có false positive, hoàn nguyên rule gây lỗi và chạy lại smoke cùng delivery trước khi tiếp tục.

### 5. Final Acceptance

Đo riêng từng mốc HPA tăng replica → Pod Pending vì thiếu capacity → Autoscaler tăng ASG → worker Ready → Pod được xếp lịch → giảm tải và thu hồi. Nếu tải chưa gây Pending, ghi giới hạn quan sát. Bổ sung kết quả DR, kiểm tra quyền dashboard, WAF và webhook sau proxy. Chốt sơ đồ hai luồng ứng dụng và quản trị, SHA ba repo, báo cáo k6, số đo RPO/RTO, chi phí và kịch bản demo đã diễn tập. Che bí mật trước khi lưu bằng chứng.

## Lịch sử triển khai observability ngày 12/12/2026

Đã triển khai Loki/Alloy/Tempo và Java Agent. Source retry PR21 merge e947c8b, main run48857934698 PASS đủ18jobs; GitOps PR31 release011df05 đã nghiệm thu backend/gateway preview, promote đủ5Rollout, thu hồi blue và full HTTPS smoke. Đã xác minh live cùng Trace ID gateway với cả UserAuth/Post/Comment trong request log, Tempo và Loki; Người vận hành đã xác nhận Grafana click-through cả Loki→Tempo và Tempo→Loki bằng ảnh đúng cùng Trace ID; Ruleavailability đã nghiệm thu live mất scrape→SlackFIRING→khôi phụcup1/ruleinactive→SlackRESOLVED; PostService vẫnReady/0restart và policytestđã xóa. Hai ruleHTTP5xx/p95 có29offline scenarios PASSCI nhưng chưa live fault. Benchmark overhead/sampling, durability/restore và SLO vẫn còn mở. Trace Gateway -> Post -> JDBC đã được nghiệm thu trong các chặng trước.

PR GitOps #30 (8145fa9) đã giới hạn pool Hikari 5/1, giảm scale-down delay còn 180 giây. Đã nghiệm thu ba migration, metrics pool thực tế, smoke backend/gateway preview, promote, cleanup bốn blue và smoke HTTPS. Sự cố controller Rollouts ở worker NotReady đã được phục hồi, nhưng trigger của node mất heartbeat chưa được xác định; cần lưu resource/placement baseline phù hợp trước nghiệm thu gây tải. Đã scale-in thủ công về hai worker1a229/1b202, mỗiASG min1/desired1/max2. Instance1b188 terminated/rootEBSdeleted sau drain và chờ ALB/lifecycle; Node cũ đã dọn. Kiểm cuối mọi workload Ready, năm PVC/attachments giữ nguyên, bốn app targetup1, BlogApp Synced/Healthy và HTTPS200; full HTTPS smoke sau chuyển Pod PASS. Chưa cài CA; lần rollout blue-green tiếp cần kiểm dung lượng và tăng tạm worker nếu cần. HPA/CA và backup/restore vẫn còn trong phạm vi; chưa coi smoke tải nhẹ là hoàn thành các chặng này. Bảng ngày 03/12 dưới đây là lịch sử, không phải trạng thái mới nhất của logs/traces.

## Kế hoạch trước khi triển khai Analysis và HPA, sau nghiệm thu availability alert ngày 12/12/2026

Cập nhật sau PR GitOps33: đã merge script k6 và evidence tại aa66b9f; ba lượt đọc1VU/30s,1VU/3m,3VU/3m đạt, lượt3VU có1425/1425checks/0HTTPfailures và Hikari pending0/max5 tại mẫu quan sát. Đã chuyển sang chuẩn bị blue-green analysis. Preflight live: hai worker và năm Rollout healthy, Rollouts controllerv1.10.2; chưa cóAnalysisTemplate/AnalysisRun. RDS backup active/retention1ngày/encrypted có restore window, chưa thử restore và chưa kiểmbackupetcd/state/key. Đề xuất trước mắt chỉ thêm AnalysisTemplate kiểmscrapeđúngrevision, chưa gắn gate hoặc tạo release lỗi. Xem [hướng dẫn analysis](https://github.com/Vinh5905/blog-gitops/blob/main/docs/bluegreen-analysis.md). Các bước dưới vẫn là thứ tự tổng thể; bước1 đã có baseline nhỏ.

1. Chuẩn bị k6 smoke/baseline tải nhẹ, bắt đầu ítVU/ngắn để kiểm script, traffic và metric trên hai worker. Đo throughput, errors/p95 và CPU/RAM/Hikari theo thời gian; chưa tự tăng node hoặc coi low-loadsmoke là SLO.
2. Rà backup nền trước bài lỗi, rồi hoàn thiện blue-green analysis/abort/revert và các controlled HTTP alert test phù hợp.
3. HPA trên capacity có sẵn, sau đó CA hai ASG với bài scale2–4worker; giữ ownershipreplicas/desired và PDB/drain trong nghiệm thu.
4. Backup/restore drills với dữ liệu thật trong môi trường phục hồi cô lập; đoRPO/RTO, hoàn thiện monitoring/SLO/cost evidence.

## 0. Nhật ký kế hoạch ngày 03/12/2026

Tại mốc 03/12, Cloudflare mới ở bước nghiên cứu. Kế hoạch chính thức ngày 12/12 ở đầu trang đã đưa Access, Tunnel và bảo vệ ứng dụng vào chặng 3–4.

| Phần | Bằng chứng hiện có | Phần còn lại |
| --- | --- | --- |
| Metrics và dashboard | Trước lần tắt dev 03/12: stack Synced/Healthy/Succeeded; bốn Java target up=1 qua PodMonitor; dashboard sáu panel đã provision từ Git; ba PVC Bound và EBS detach an toàn | Kiểm baseline dưới tải, nhãn environment/release còn thiếu và tách active/preview trong bài nghiệm thu release |
| Alerting | Ba rule mất metrics/HTTP5xx/p95 đã nạp health=ok; Slack receiver/Secret mount/config reload đã kiểm; monitoring Synced/Healthy/Succeeded sau GitOps PR #17 | Đã nghiệm thu test tạm Alertmanager -> Slack FIRING/RESOLVED, user xác nhận hai tin; counter0->2/failed0. Còn kiểm logic ba rule bằng dữ liệu/lỗi có kiểm soát, rà rule hạ tầng sẵn có, routing và external probe |
| Logs/traces | Chốt Alloy -> Loki/Tempo và Java instrumentation | Chưa có manifest Alloy/Loki/Tempo trong repo hoặc bằng chứng ingestion/correlation/request gateway-backend-JDBC |
| Blue-green | Đã preview/promote thành công các release trước, manual promotion và delay 300s | Hoàn thiện bài release lỗi, analysis khi đã có metrics, abort/revert và bằng chứng |
| HPA | Metrics Server đã cung cấp CPU/RAM; workload có requests | Chưa có manifest HPA được nghiệm thu; target Rollout, ownership replicas và stabilization cần cấu hình |
| Cluster Autoscaler | Hai ASG riêng AZ, baseline một worker/AZ, tối đa hai worker/AZ; bootstrap/join/serving CSR tự động đã kiểm | Cài CA/IAM/discovery và nghiệm thu tự scale-out/in thực sự trong tổng giới hạn 2-4 worker |
| Backup/restore | Terraform RDS có backup_retention_period=1; có runbook nhiều lớp | Kiểm trạng thái backup thật; lịch/retention/encryption/permissions; restore RDS/etcd/state/key/config và số đo RPO/RTO chưa nghiệm thu |
| Cloudflare | Mới nghiên cứu Access/Tunnel, WAF/rate limiting, Turnstile tùy chọn | Chưa chọn hostname/policy, chưa triển khai; làm sau các năng lực dev cốt lõi |

Thứ tự lịch sử đi từ logging, tracing đến Analysis, HPA và CA. Giữ đường SSM cho dashboard trong khi chờ nghiệm thu Access.

Luồng autoscaling cần chứng minh: tải làm HPA tăng replicas -> Pod không xếp được vì thiếu tài nguyên -> CA tăng desired ASG phù hợp -> bootstrap/join Node Ready -> Pod chạy; giảm tải thì giảm Pod và thu hồi Node theo stabilization/PDB/drain/NTH. HPA CPU/RAM dùng Metrics Server; CA không chỉ dựa vào một ngưỡng CPU EC2. Phối hợp Terraform desired và Argo/Helm replicas để các controller không kéo ngược giá trị.

Restore tập trung: RDS vào DB kiểm thử riêng rồi xác minh dữ liệu/migration history; etcd cùng PKI/signing/encryption config liên quan trong môi trường cô lập; Terraform state với backend/version/key access; age key/repo credentials và GitOps release có thể phục hồi. Telemetry PVC có chính sách phục hồi tùy mục tiêu giữ dữ liệu; Git không thay backup DB/etcd/private keys. Chưa tự sửa source, cài HPA/CA hoặc tạo/restore tài nguyên AWS trong lần cập nhật kế hoạch này.


Ghi nhận lịch sử ngày 03/12: dev đã bật lại tối03/12, node/workload/monitoring đã hồi phục và Slack delivery đã nghiệm thu; kiểm trạng thái live lại trước lần thao tác tiếp theo. Đọc [trạng thái bật/tắt](dev-power-state.md) và [nhật ký monitoring](https://github.com/Vinh5905/blog-gitops/blob/main/docs/monitoring-dev.md) khi resume. Slack routing/delivery đã được thử thực tế; chưa nghiệm thu logic ba rule với lỗi thật, logging/tracing, external probe hoặc đầy đủ SLO.

## 1. Điểm xuất phát 18/11 đã có bằng chứng (lịch sử)

| Phần | Kết quả đã nhận hoặc đã kiểm tra | Việc còn phải xác nhận |
| --- | --- | --- |
| AWS và cluster | Terraform foundation/cluster, SSM, kubeadm, Calico/CCM, worker tự join/drain đã có output ở các phiên trước | Trạng thái đang chạy, worker hiện tại và kubelet serving certificate khi mở phiên |
| GitOps nền | AppProject/root, namespace Application và Argo CD/CMP/SOPS smoke đã chạy thành công | Các Application nền còn Synced/Healthy và key/repo access dùng được |
| Platform | Rollouts controller, EBS CSI, PVC gp3, Metrics Server và Traefik NodePort đã có kết quả trong chat | Đường HTTPS đầy đủ tới BlogApp sau khi triển khai workload |
| Database | Ba DB `userdb`, `postdb`, `commentdb` cùng sáu tài khoản runtime/migrator đã kiểm kết nối | Schema trên RDS, quyền migration và startup app với tài khoản runtime |
| Source CI | Lượt main `44146759589`, source SHA `1944bd2d79ac998eb4a4491889d611916b665190`, cả hai job publish thành công | Chọn và kiểm release metadata, registry pull từ cluster |
| Migration artifact | Digest ba Flyway image đã đọc từ GHCR, migration local MySQL 8.4 đã qua | Chạy chính các artifact đó trên RDS dev |
| Chart app | Checkout GitOps có chart khung, CMP smoke Secret và `values.yaml` rỗng | Config thật, Job, Service, Rollout, ingress và resource policy của app |
| Các bổ sung | Checkov, webhook/auto-sync, stack observability, HPA/CA đã có kế hoạch | Implementation và bằng chứng nghiệm thu |

Trạng thái cluster trong bảng dựa trên bằng chứng các phiên trước. Lần chỉnh kế hoạch này đọc checkout và hồ sơ, chưa gọi AWS hoặc Kubernetes để kiểm tra lại môi trường đang chạy.

Metadata release được chọn từ pipeline thành công. Khi cần build source mới để bổ sung metrics/agent, chọn candidate mới đã qua CI và cập nhật danh sách digest trong GitOps theo release đó. [Lượt publish đã xác nhận](https://github.com/Vinh5905/blog_app_microservices/actions/runs/44146759589).

## 2. Quyết định triển khai dev

- Terraform quản lý AWS; Ansible quản lý bootstrap cluster, Argo CD và CMP; GitOps quản lý các platform Application, app, policy và dashboard.
- Config Application sử dụng CMP/SOPS, chuẩn bị Secret/ConfigMap trước Application app chạy PreSync migration.
- App và migration sử dụng registry digest đã kiểm chứng. Runtime đặt `FLYWAY_ENABLED=false`, Hibernate validate schema và dùng DB user có quyền runtime.
- Tracing đi qua OpenTelemetry Java Agent → Alloy → Tempo. Alloy đồng thời thu log → Loki; Prometheus scrape metrics và Alertmanager xử lý cảnh báo.
- Dev dùng GitHub Actions/GHCR hiện có. Checkov bổ sung vào CI `blog-infra` và `blog-gitops`.
- Bật webhook/auto-sync cho app sau khi config/migration/R1 ổn định. Ban đầu dùng `selfHeal: true`, `prune: false`, giữ polling dự phòng.
- HPA, Cluster Autoscaler, launch/join/drain và backup/restore nằm trong phạm vi nghiệm thu dev theo kế hoạch gốc.

## 3. Lộ trình gốc và các tiêu chí kiểm tra lại

| Chặng | Phần code trọng tâm sẽ hướng dẫn | Chạy ở đâu | Kết quả để chuyển bước |
| --- | --- | --- | --- |
| A | Kiểm tra lại identity, node, TLS, Argo/platform và registry pull | Git Bash local để mở SSM, automation host chạy Ansible | Xác định đúng dev và các dependency sẵn sàng |
| B | ConfigMap/Secret thật trong chart, values và SOPS | Sửa ở `blog-gitops` local, push rồi sync config Application | Config Synced/Healthy, tên/key Secret đúng contract app |
| C | Ba Flyway PreSync Job theo digest | `blog-gitops`, full sync qua Argo CD | RDS có schema đúng, history/checksum qua, lỗi migration chặn rollout |
| D | Năm workload, active/preview Services, ingress và probes/resources | `blog-gitops`, AWS ALB/DNS/TLS do infra sở hữu | R1 chạy, smoke qua URL HTTPS dev thành công |
| E | Checkov cho Terraform và manifest đã render | Workflow ở infra/GitOps, review baseline rồi enforce | PR lỗi bị chặn, PR sửa qua required checks |
| F | Endpoint HTTPS webhook, shared secret và Application auto-sync | Infra cấu hình Argo, GitOps Application, GitHub repo Settings | Merge GitOps tự refresh/sync, đúng revision, polling fallback đạt |
| G | Prometheus/Grafana/Alertmanager, Loki/Tempo, một release Alloy và Java agent | Infra cho storage/IAM cần thiết, GitOps cho chart/values, source PR cho instrumentation | Request thật có metrics/log/trace liên kết, alert firing/resolved |
| H | Blue-green R2, preview smoke, analysis, promote/abort và revert | Source/GitOps cùng Argo Rollouts | Giữ được bản đang phục vụ khi release lỗi, revert hội tụ về digest tốt |
| I | HPA → Cluster Autoscaler → ASG và kiểm launch/drain | HPA/CA qua GitOps, IAM/ASG/lifecycle qua infra | Tải làm tăng pod/node, giảm tải drain được, Terraform không giành desired |
| J | Backup/restore và tổng hợp kết quả | Runbook từng lớp | Đối chiếu thêm năm chặng chính thức ở đầu trang trước khi chốt dev |

Chặng C và D là hai phần của cùng Application app. Chart được hoàn thiện trước lần full sync đầu tiên để Job có dependency và workload đích rõ ràng. Chặng E có thể làm song song B–D. Chặng G cần hoàn tất trước bài analysis dựa trên Prometheus ở H.

### A. Mở lại môi trường và xác nhận nền

Lấy lại output Terraform cần thiết như automation instance, địa chỉ/port RDS và hostname dev. Trong phiên SSM trên automation host, xác nhận checkout và venv, inventory, node/worker hiện tại, Application/pod nền và `kubectl top`.

Nếu `logs`/`exec` gặp TLS, xem signer/requestor/SAN của CSR và serving certificate đúng worker hiện tại trước khi xử lý. Khi worker thay mới, đưa việc cấp/gia hạn serving certificate vào runbook vận hành để các bước metrics, logs và exec hoạt động ổn định.

Xác nhận cách kubelet pull GHCR theo visibility của package. Nếu dùng package private, Secret pull cần tồn tại trong namespace workload và được ServiceAccount tham chiếu trước sync.

### B. Bước bắt đầu ngay sau tài liệu này

Hướng dẫn tạo các template config trong `charts/blogapp/templates/`, bổ sung contract vào `charts/blogapp/values.yaml`, điền cấu hình thường trong `environments/dev/values.yaml` và mã hóa giá trị thật vào `secrets.enc.yaml`.

| Consumer | Cấu hình cần có |
| --- | --- |
| Backend | `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET`, `JWT_EXPIRATION_SECONDS`, `FLYWAY_ENABLED=false` |
| Gateway | `AUTH_SERVICE_URL`, `POST_SERVICE_URL`, `COMMENT_SERVICE_URL` trỏ Service DNS của ba backend |
| Flyway Job | `FLYWAY_URL`, `FLYWAY_USER`, `FLYWAY_PASSWORD` với user migrator đúng DB |
| Chart/release | Tên Secret/ConfigMap, image digest, config revision và các giá trị dùng chung được xác nhận từ source |

Khớp tên environment với code source tại release được chọn. JDBC kết nối RDS có CA/hostname verification và trust store phù hợp. Các password runtime/migrator, JWT secret và key giải mã được đưa vào luồng secret đã có.

Sau khi code render được với synthetic values, push GitOps và kiểm tra config Application. Việc kiểm cluster ở bước này chỉ cần xác nhận metadata, tên/key và trạng thái tài nguyên. Mỗi template dùng dữ liệu thật thay phần smoke khi contract đã đầy đủ.

### C–D. Migration và lần phát hành R1

- Tạo `release-values.yaml` cùng metadata release tham chiếu candidate năm image app và contract riêng ba image migration.
- Hoàn thiện ServiceAccount/pull config, ba PreSync Job, năm workload và Services. Mỗi Job có deadline/retry hữu hạn, dùng user migrator của DB tương ứng.
- Hoàn thiện ingress `/` và `/api`, active/preview selector, requests/limits, readiness/liveness/startup và NetworkPolicy theo đường kết nối thực tế. Cập nhật AppProject cho đúng các kind chart render.
- Sync config đúng revision trước, sau đó full sync app. Kiểm tra Job, schema history, pod Ready, ALB target, TLS và smoke qua hostname thật.
- Dành R2 cho bài blue-green sau khi R1 đã có traffic. Ở chặng R1, tập trung một bản release và giá trị cấu hình xác định được.

### E–F. CI hạ tầng/GitOps và triển khai theo sự kiện

Checkov ở infra gồm Terraform root/module nội bộ, kết hợp fmt/validate và quy trình plan/apply hiện có. GitOps CI render config/app bằng fixture giả, kiểm schema/CRD, policy và release digest. Cấu hình scanner lỗi hoặc render lỗi phải làm check thất bại.

Pin tool/action, rà baseline, chọn Check ID cần enforce, ghi ngoại lệ có phạm vi rõ và thêm required check sau khi workflow chạy được. Thực hiện một PR lỗi rồi sửa để chứng minh gate.

Chuẩn bị HTTPS `/api/webhook` mà GitHub truy cập được, shared secret khớp GitHub/Argo CD và route trong hạ tầng hiện có. Commit digest ở GitOps là đầu vào triển khai. Khi release đổi cả config và app, xác nhận config revision trước khi đưa cập nhật app vào auto-sync.

Webhook refresh Application, auto-sync thực hiện sync theo policy, Rollouts điều khiển chuyển traffic. Với blue-green `autoPromotionEnabled: false`, một sync thành công có thể cần bước kiểm preview/promote để hoàn tất release. Kiểm webhook delivery, revision, timeline sync và polling fallback.

### G. Observability dùng chung Alloy

1. Prometheus/Grafana/Alertmanager và exporters, PVC gp3, ServiceMonitor/PodMonitor và dashboard ban đầu.
2. Loki và Tempo với retention/tài nguyên phù hợp dev. Chốt storage backend theo chart version; tạo S3/IAM role theo ServiceAccount khi sử dụng object storage.
3. Một Helm release Alloy dạng DaemonSet, thu log đúng node và nhận OTLP qua Service nội bộ. Cấu hình memory limiter/batch/queue/retry và metrics sức khỏe collector.
4. Gateway Prometheus endpoint/quyền scrape đã được phát hành và triển khai. Source PR còn lại cho log JSON có trace ID và Java agent đã pin trong gateway/ba backend. Tạo release mới qua CI rồi cập nhật digest GitOps.
5. Kiểm request gateway → backend → JDBC trong Tempo, log liên kết từ Grafana, metrics gắn service/environment/release. Kiểm alert firing/resolved và external probe ngoài cluster.

Metrics Server cung cấp resource metrics cho HPA. Prometheus cung cấp metrics vận hành, dashboard và query analysis của release.

### H–I. Rollout, autoscaling và phục hồi khi lỗi

Thử preview R2, smoke có JWT, analysis rồi promote. Dùng release lỗi có kiểm soát để kiểm abort và revert GitOps, đối chiếu active selector/digest sau phục hồi. Migration tuân thủ expand/migrate/contract để ứng dụng R1 còn chạy được khi revert.

Tạo HPA `autoscaling/v2` trỏ đúng `argoproj.io/v1alpha1`/`Rollout`, khai báo requests và phối hợp trường replicas giữa chart/Argo/HPA. Kiểm HPA tăng pod trên capacity hiện có trước khi thử mở rộng node.

Cài Cluster Autoscaler phiên bản tương thích cluster, role OIDC đúng quyền và discovery ASG đúng tag. Tạo tải khiến pod Pending vì thiếu capacity, quan sát desired tăng → worker launch → tự join → Node Ready → pod Ready. Sau giảm tải, quan sát HPA/CA stabilization, drain/PDB/NTH và không mất dữ liệu PVC. Rà Terraform plan để xác nhận desired không bị kéo về giá trị bootstrap.

Kiểm thêm giới hạn max worker, thiếu capacity và lỗi bootstrap theo kịch bản có giới hạn của chương vận hành. Dùng worker/AZ/PVC hiện tại để xác định khả năng reschedule thực tế.

### J. Nghiệm thu và báo cáo

Thực hiện restore RDS vào DB kiểm thử riêng và kiểm data/history, thử phục hồi etcd/Secret/config/key/state theo runbook phù hợp. Ghi thời gian, phạm vi, RPO/RTO thực đo, và cách thu hồi tài nguyên tạm.

Hồ sơ demo gồm source/infra/GitOps SHA, pipeline/artifact/digest, log migration, webhook delivery, Argo revision, preview/promote/abort/revert, dashboard/log/trace, HPA/CA/node timeline, alert và báo cáo restore. [Checklist gốc](04-nghiem-thu-va-van-hanh.md#10-checklist-dev-hoàn-chỉnh).

## 4. Quy ước cho các lượt hướng dẫn tiếp theo

1. Mỗi lượt chọn một đầu ra cụ thể của chặng đang làm và kiểm tra dependency tối thiểu của đầu ra đó.
2. Đưa file/code trọng tâm trước, giải thích field gắn với mục đích, rồi dùng các kiểm tra trực tiếp của tính năng. Fixture/negative test được thêm khi chứng minh gate hoặc bảo vệ một regression cụ thể.
3. Ghi rõ lệnh chạy tại Git Bash Windows, automation host SSM hay qua Ansible trên control plane. Cú pháp shell được viết đúng cho nơi chạy.
4. Thay đổi được tạo ở repo local, kiểm render/validate, commit/push theo yêu cầu đã có rồi deploy bằng cơ chế sở hữu tương ứng. Theo dõi bước đã chạy đến kết quả, sửa lỗi có thể phục hồi trong phạm vi đang làm.
5. Ghi trạng thái đã có code, đã qua CI và đã chạy trên dev riêng theo bằng chứng. Mỗi checkpoint cập nhật [tiến độ](tien-do-dev.md) với lệnh/kết quả thực tế.
6. Giữ cấu hình/key nhạy cảm ngoài log và artifact công khai. Tạo các giá trị giả cho việc kiểm CI/render.

Để bắt đầu phiên mới, đọc [bảng nghiệm thu](tien-do-dev.md) rồi chọn phần còn thiếu trong [checklist vận hành](04-nghiem-thu-va-van-hanh.md).
