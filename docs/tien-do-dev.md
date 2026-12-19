# Tiến độ dev và điểm tiếp tục

## 19/12/2026 · Chuyển sang Final Acceptance

Đã có [backup định kỳ và giám sát](runbooks/08-backup-monitoring.md), [Tunnel và Access](https://github.com/Vinh5905/blog-gitops/blob/main/docs/cloudflare-tunnel-dev.md), [bảo vệ web](cloudflare-security-dev.md) và [GitHub Webhook](https://github.com/Vinh5905/blog-gitops/blob/main/docs/github-webhook-dev.md). PR GitOps #83 đã kích hoạt refresh trên `main`. Argo CD ghi nhận revision `ee24e97`. Xem [phiếu đo](final-acceptance-dev.md) cho các việc còn mở và [lịch sử nguồn](dev-power-state.md) khi bật lại dev.

## Các lần nghiệm thu trước

**16/12/2026 · [EBS Grafana 1b → 1a](runbooks/06-ebs-grafana-cross-az.md).** Đạt checksum, SQLite và cleanup. Chưa thử cutover.

**16/12/2026 · [DR control plane Level 2](runbooks/07-control-plane-dr.md).** Đã thay máy trên dev, kiểm tra hai marker, 59/59 Pod Ready, smoke HTTPS và hai Terraform plan sạch. Cloudflared còn Missing từ trước. Đã kiểm chứng backup mới `20261216T034856Z` và xóa bộ rollback EC2/EBS/snapshot. Tiếp theo tự động hóa lịch và đo RPO/RTO.

## 16/12/2026 — Nghiệm thu RDS trên tài khoản dev mới

[PITR và phục hồi chọn lọc](runbooks/05-rds-pitr-selective-recovery.md) đạt đủ 1.000 dòng. Đã dọn RDS tạm và rule mạng. Chưa đo thời gian phục hồi toàn trình.

## 13/12/2026 — 3.6c Review và merge GitOps Tunnel PR 55

Tự review phần Tunnel, bổ sung quy tắc SOPS cho secrets/dev, kiểm tra ciphertext và 5 ca hồi quy cho bootstrap Secret. Test SOPS thực với token giả PASS, không giải mã token thật hoặc đọc age private key. PR https://github.com/Vinh5905/blog-gitops/pull/55 squash merge thành 93dabcabd715ca268376368853b01d87458e5f69 lúc 05:16:36 UTC (12:16:36 ICT). CI https://github.com/Vinh5905/blog-gitops/actions/runs/49070655368 PASS toàn bộ, gồm CLI token-file trên image ghim digest chạy non-root/read-only/network none và các gate GitOps hiện có.

GitOps main đã có cấu hình nhưng chưa bootstrap AppProject hoặc Secret, chưa sync connector, chưa có route và chưa kiểm thử Access/MFA live. Root có thể nhận Application mới sau merge, Application này vẫn sync thủ công. Không bật AWS. Bước tiếp theo cần người vận hành bật control plane và worker để triển khai, theo SSM tương tác. Những commit backup và chỉnh sửa infra trước đó chưa được gộp vào PR GitOps này.

## 13/12/2026 — 3.6b Chuẩn bị connector Kubernetes offline

Người vận hành xác nhận đã chạy script mã hóa token. Kiểm tra chỉ ciphertext và metadata cho thấy Secret đúng namespace cloudflare-tunnel, tên cloudflared-token và key token. Không giải mã, không đọc age private key. GitOps nhánh feat/cloudflare-tunnel thêm AppProject riêng, Application sync thủ công, ServiceAccount không gắn API token và Deployment một replica. Image 2026.12.0 được xác minh manifest registry và ghim digest cfe98613e211b393c5dd7dfd7adc4d302a16d87d7601b5f193edf343cc1e0254.

Chuẩn bị script nạp Secret tương tác qua SSM, cùng mô hình Grafana. Bản SOPS là backup, chưa có reconcile tự động cho Secret. Cần người vận hành nhập token vào prompt ẩn trên control plane trong bước live. Chưa tạo Secret hoặc Deployment trên cluster. Chi tiết ở blog-gitops/docs/cloudflare-tunnel-dev.md.

PASS kubectl kustomize, gate Ruby kiểm quyền/namespace/không nhúng token/manual sync, YAML workflow CI và diff check. Test bootstrap với token giả PASS không in token và chặn stdin không tương tác, không gọi cluster. Chưa chạy container runtime, egress hoặc full CI. Python tạm lỗi ensurepip/interpreter đã được thay bằng Ruby cho kiểm tra YAML. Chưa commit/push/merge. Chuẩn bị file không cần bật AWS. Khi đến nghiệm thu live cần control plane, worker và dịch vụ dashboard hoạt động; automation host chỉ cần nếu dùng playbook qua host.

## 13/12/2026 — 3.6a Tunnel đã tạo, chuẩn bị mã hóa token

Ảnh xác nhận Tunnel blogapp-dev-dashboards có ID d3e199ca-f36b-4fdd-94c5-6c192753b268. Chưa có bằng chứng connector kết nối. GitOps nhánh feat/cloudflare-tunnel từ origin/main a59958a thêm scripts/encrypt-cloudflared-token.py và docs/cloudflare-tunnel-dev.md. Script nhập token ẩn trên Mac, mã hóa Secret cloudflare-tunnel/cloudflared-token bằng public recipient sẵn có qua SOPS stdin. File đích secrets/dev/cloudflared-token.enc.yaml chưa được Application quản lý. Không đọc age private key, chưa nhập token thật, chưa giải mã hoặc apply.

Kiểm tra script với token giả đã PASS mã hóa SOPS, quyền 0600 và từ chối ghi đè. git diff --check PASS với core.autocrlf=input. Chưa commit hoặc push. Bước nhỏ tiếp theo là người vận hành chạy script với token thật, sau đó chuẩn bị Deployment, AppProject và cơ chế nạp Secret. Chưa sửa Deployment trong bước này.

## 13/12/2026 — 3.5 Người vận hành đã lưu Access Application

Người vận hành xác nhận đã lưu Application Argo CD. Hướng dẫn cấu hình hostname argocd-dev.todicode.tech, hai email cụ thể, Google IdP và MFA TOTP 8 giờ. Chưa đọc lại cấu hình đã lưu hoặc kiểm thử allow/deny và MFA qua ứng dụng. Tiếp theo hướng dẫn tạo remotely-managed Cloudflare Tunnel tên blogapp-dev-dashboards, dừng ở màn hình cài connector. Dự kiến cloudflared chạy trong Kubernetes, cấu hình qua GitOps, token được giữ bí mật. Chưa xác nhận Tunnel đã tạo, chưa deploy connector hoặc tạo route.

## 13/12/2026 — 3.4d Đối chiếu cấu hình MFA tổ chức

Ảnh xác nhận Authenticator application On, thời hạn 8 hours, Use identity provider MFA Off và Apply global MFA settings by default chưa chọn. Chưa có bằng chứng đăng ký TOTP hay kiểm thử MFA. Bước 3.5 hướng dẫn tạo Access Application đầu tiên cho argocd-dev.todicode.tech, chỉ Google IdP, Allow email cụ thể và Custom MFA settings với TOTP 8 giờ. Chưa tạo Tunnel hoặc công bố route.

## 13/12/2026 — 3.4c Google IdP Test thành công, PKCE tắt

Người vận hành xác nhận đã Save Google IdP và Test đăng nhập thành công. PKCE do người vận hành tắt. Chưa kiểm thử Access Application, danh sách email hoặc MFA. Bước tiếp theo chuẩn bị Independent MFA trong Access settings, đề xuất Authenticator application và thời hạn 8 giờ. Áp dụng yêu cầu MFA riêng cho từng dashboard khi tạo Application để giới hạn phạm vi. Tham khảo https://developers.cloudflare.com/cloudflare-one/access-controls/access-settings/independent-mfa/.

## 13/12/2026 — 3.4b Người vận hành đã tạo OAuth client

Người vận hành xác nhận hoàn thành consent screen và tạo OAuth client. Hướng dẫn dùng Web application, origin https://todicode.cloudflareaccess.com và callback https://todicode.cloudflareaccess.com/cdn-cgi/access/callback. Chưa đọc hoặc lưu Client Secret. Tiếp theo nhập trực tiếp vào Zero Trust > Integrations > Identity providers > Google và chạy Test. Chưa xác minh đăng nhập thành công hoặc MFA.

## 13/12/2026 — 3.4a Tạo Google Cloud Project

Ảnh Google Cloud Console xác nhận project todicode-zero-trust đã được tạo và chọn. Tiếp theo cấu hình OAuth consent screen với tên Todicode Zero Trust, audience External và email quản trị. Chưa tạo OAuth client hoặc cấu hình Google IdP tại Cloudflare.

## 13/12/2026 — 3.3 Xác nhận tổ chức Zero Trust

Ảnh Account details xác nhận Team domain đã đổi thành todicode.cloudflareaccess.com. Dùng https://todicode.cloudflareaccess.com/cdn-cgi/access/callback khi tạo OAuth client theo [hướng dẫn Google của Cloudflare](https://developers.cloudflare.com/cloudflare-one/integrations/identity-providers/google/). Chưa cấu hình đăng nhập Google, chính sách Access hoặc MFA. Bước 3.4a là tạo project Google Cloud riêng cho đăng nhập dashboard.

## 12/12/2026 — 3.2d Xác minh DNS sau khi kích hoạt

Resolver máy và Google DNS đều trả magnolia.ns.cloudflare.com và moura.ns.cloudflare.com. Bốn CNAME khớp file import. HTTPS thông thường trả 200 cho BlogApp, OIDC discovery và JWKS. App và OIDC vẫn trả trực tiếp CNAME AWS (DNS only). Thông báo kích hoạt zone không xác nhận proxy cho từng hostname. Chưa kiểm tra lại delivery webhook có chữ ký.

Tiếp theo kiểm tra tổ chức Zero Trust trong tài khoản quản lý zone. Nếu chưa có, tạo team gói Free. Chưa mở dashboard cho đến khi có Access và MFA.

## 12/12/2026 — 3.2c RDAP đã ghi nhận Cloudflare

Sau lỗi Save, kiểm tra lại RDAP thấy đúng magnolia.ns.cloudflare.com và moura.ns.cloudflare.com, delegationSigned=false. Chưa rõ nguyên nhân lỗi cũ. Resolver máy vẫn trả NS OrderBox nhưng cả bốn CNAME khớp. HTTPS không ép IP trả 200 cho app, discovery và JWKS. GET /api/webhook trả 400, chưa thử delivery có chữ ký. Giữ DNS only và Security Group hiện tại. Kiểm tra lại khi Cloudflare Active và resolver cập nhật.

## 12/12/2026 — 3.2b Namify báo lỗi khi lưu Custom nameservers

Sau khi tải lại và xác minh trình duyệt, Save vẫn báo “Something went wrong, please try again!”. RDAP vẫn trả bốn NS cont603385, Google DNS trả NS tech-domains. Chưa xác nhận chuyển thành công. Nhờ Namify kiểm tra mapping domain và lỗi lưu trước khi thử tiếp.

Resolver cục bộ trả NXDOMAIN cho truy vấn A của app và OIDC. Google DNS vẫn trả CNAME và IP. Dùng curl --resolve với IP vừa tra, giữ hostname và kiểm tra TLS, trang chủ và OIDC discovery đều trả 200. Chưa xác định nguyên nhân chênh lệch DNS. Sau khi xử lý cần kiểm tra lại không ép IP.

## 12/12/2026 — 3.2b Chuẩn bị zone Cloudflare, chưa chuyển NS

Quick scan trả 0 bản ghi. Sau khi nhập file, giao diện hiển thị 4 CNAME DNS only, TTL 600 giây. Cloudflare cấp magnolia.ns.cloudflare.com và moura.ns.cloudflare.com. Truy vấn trực tiếp cả hai từ máy kiểm tra bị timeout, chưa xác minh được câu trả lời CNAME.

Registrar hiển thị get-tech, Cloudflare nhận diện cont603385, resolver trả tech-domains (đều thuộc OrderBox). RDAP xác nhận delegationSigned=false và bốn NS đã đăng ký để rollback là cont603385.venus.orderbox-dns.com, cont603385.mercury.orderbox-dns.com, cont603385.mars.orderbox-dns.com và cont603385.earth.orderbox-dns.com. SOA trả tech-domains.earth.orderbox-dns.com. Người vận hành báo bảng DNS ở registrar trống nhưng cả bốn CNAME công khai vẫn khớp file import. Chưa xác nhận các dịch vụ ngoài BlogApp. Giữ ALB nhận lưu lượng trực tiếp khi ứng dụng dùng DNS only.

## 12/12/2026 — 3.2a Đối chiếu DNS công khai trước khi chuyển zone

Người vận hành xác nhận quản lý cả domain và Cloudflare. Qua dig CNAME, dev.blogapp trỏ ALB và oidc.dev.blogapp trỏ CloudFront. Hai CNAME xác thực khớp DescribeCertificate của ACM ở Singapore và us-east-1, trạng thái ISSUED. Trang chủ, OIDC discovery và JWKS trả HTTP 200. Dự kiến giữ cả bốn ở DNS only trong lần chuyển đầu. Không đưa private zone API lên DNS công khai.

Chưa đổi nameserver. Cần đối chiếu export đầy đủ ở nhà cung cấp DNS hiện tại với Cloudflare, gồm dịch vụ khác, MX, TXT, CAA, wildcard, delegation và DNSSEC. Không dựa riêng vào quick scan. Trước chuyển cần lưu NS cũ và giữ zone cũ hoạt động để có đường lui. Sau chuyển kiểm tra lại cả bốn CNAME, HTTPS, OIDC và webhook.

## 12/12/2026 — 3.1 Kiểm kê Dashboard Access & Zero Trust (chỉ đọc)

14:53 UTC, kiểm tra qua SSM bằng kubectl get svc, deploy, ds và ingress trên các namespace. argocd-server 1/1, ClusterIP 80/443, server.insecure=true, Ingress chỉ khớp Exact /api/webhook. monitoring-grafana 1/1, ClusterIP 80. Controller Rollouts 2/2, chart tắt dashboard, chưa thấy Service dashboard hoặc Deployment/DaemonSet cloudflared. Giữ SSM, port-forward và webhook hiện tại. Cần xác minh bảo vệ chặng connector tới Service và giới hạn quyền dashboard Rollouts trước khi mở route.

dig NS todicode.tech trả nameserver OrderBox. Route 53 api.dev.blogapp.todicode.tech là private zone. CNAME dev.blogapp.todicode.tech trỏ ALB, SAN đang phục vụ chỉ có hostname này. Cả ba tên trong kế hoạch và ba lựa chọn một cấp đều trả NXDOMAIN tại thời điểm kiểm tra. Chưa xác minh quyền quản trị zone, bản ghi đầy đủ hoặc gói Cloudflare của chủ domain.

Đề xuất nếu dùng full setup với [Universal SSL](https://developers.cloudflare.com/ssl/edge-certificates/universal-ssl/limitations/) của zone todicode.tech thì dùng argocd-dev, grafana-dev và rollouts-dev trực tiếp dưới domain gốc. [Zero Trust Free](https://www.cloudflare.com/plans/) có thể đủ cho nhóm nhỏ. Chưa chốt DNS hoặc phát sinh tài nguyên. Trước khi chuyển nameserver phải kiểm kê toàn zone, gồm xác thực ACM, OIDC và dịch vụ ngoài dự án. Nếu không kiểm soát domain gốc, cân nhắc domain riêng hoặc giữ SSM. Tạo Access và MFA trước khi công bố route. Kiểm tra tài nguyên worker, chi phí NAT và chính sách mạng trước khi cài connector.

## 12/12/2026 — 2.5–2.6 Self-heal, Prune và tổng kết GitOps

Chặng 2 đạt trong phạm vi đã thống nhất. GitOps main a59958a, webhook của PR #54 kích hoạt refresh, root sync sau 7 giây tính từ merge. Đã quan sát refresh định kỳ. Theo quyết định của người vận hành, bỏ qua thử commit khi mất webhook. Giữ promote Green thủ công và tắt auto-prune cho cả 15 Application hiện hữu.

### Cách thử lại trên tài nguyên tạm

1. Chọn tên chưa dùng và nhánh test riêng ngoài đường dẫn platform root. Lượt này dùng test/argocd-reconcile-261212, thư mục tests/drill-sync-261212, commit A 3f356d1 và B 75844d3. A khai báo hai ConfigMap có hậu tố -keep và -remove, annotation drill.blogapp.dev/value=from-git, data.sample=demo. B chỉ bỏ file -remove. Tạo lại fixture khi thử lần sau vì nhánh đã dọn.
2. Tạo Application tạm drill-sync-261212 trong argocd, project blogapp-dev, đích namespace blogapp-dev, ghim SHA đầy đủ A, bật automated và selfHeal, tắt prune. Xác nhận status.resources chỉ có hai ConfigMap Synced. Ghi UID trước khi thử.
3. Chạy kubectl -n blogapp-dev annotate cm drill-sync-261212-keep drill.blogapp.dev/value=manual-drift --overwrite. 14:35:12 UTC thấy manual-drift, operation tự động thành công lúc 14:35:13. Đọc lại thấy from-git, UID không đổi.
4. Chuyển targetRevision của riêng Application thử sang B. Khi prune=false, -remove vẫn tồn tại với requiresPruning=true, Application OutOfSync nhưng Healthy. Sau khi kiểm tra UID, SHA và phạm vi xóa, bật prune riêng cho bài thử. Nếu trạng thái chưa cập nhật, yêu cầu refresh=normal bằng annotation argocd.argoproj.io/refresh trên Application thử. Lượt này đã refresh thủ công, không gọi sync thủ công. Lúc 14:36:04 UTC operation tự động Succeeded, syncResult ghi -remove Pruned, -keep Synced, UID của -keep giữ nguyên.
5. Xác minh UID, xóa Application tạm và ConfigMap còn lại rồi dọn nhánh thử sau khi kiểm tra HEAD. 14:48:43 UTC không còn hai ConfigMap, 15/15 Application Synced/Healthy. 11 bật auto-sync và selfHeal, 4 thủ công gồm blogapp-dev-config, monitoring, Loki và Tempo. Không thay đổi main.

Tiếp theo 3.1 kiểm kê đường truy cập dashboard, quyền quản lý DNS và phạm vi chứng chỉ trước khi thiết kế Cloudflare Access.

## 12/12/2026 — 2.3 Webhook đạt luồng push hợp lệ, 2.4 quan sát polling

GitHub hooks API của blog-gitops xác nhận push, JSON, HTTPS /api/webhook và bật xác minh SSL. Delivery 208f1a6a-f637-11f1-8853-9309392830e8 cho refs/heads/main SHA a59958a sau merge PR #54 lúc 14:20:04 UTC, HTTP 200 lúc 14:20:06.691 UTC theo delivered_at. Có header X-Hub-Signature-256 và cấu hình secret hai phía. Qua SSM, chỉ kiểm tra điều kiện có giá trị tại webhook.github.secret, không ghi khóa hoặc chữ ký. Ingress Traefik khớp Exact /api/webhook tới argocd-server. HTTPS xác nhận ở đầu vào công khai, không kết luận TLS xuyên suốt. Log argocd-server lúc 14:20:06 UTC nhận push main, yêu cầu refresh platform-root-dev qua webhook. Root tự sync đúng SHA lúc 14:20:11 UTC. Chưa thử chữ ký sai.

argocd-cm có timeout.reconciliation 120s và jitter 60s. Đối chiếu lịch sử delivery GitHub với log argocd-application-controller-0 từ 14:20:12 UTC. Root refresh vì comparison expired rồi hoàn tất reconcile lúc 14:23:05 và 14:26:35 UTC, không có delivery mới trong khoảng này. Đây là bằng chứng refresh định kỳ, chưa chứng minh phát hiện commit mới khi webhook gián đoạn. Không tắt webhook, không tạo commit thử hoặc force refresh. Nếu cần thử đầy đủ, dùng nguồn Git thử riêng không có webhook và tài nguyên vô hại, so SHA trước/sau, kiểm tra log controller và dọn bài thử.

## 12/12/2026 — 2.2d–e Nghiệm thu Alloy sau merge (đạt)

[GitOps #54](https://github.com/Vinh5905/blog-gitops/pull/54) merge 14:20:04 UTC vào main a59958a2812bd288b2c8696db6944a04a24a848d. Qua SSM, kubectl -n argocd get applications.argoproj.io -o json xác nhận platform-root-dev tự sync đúng SHA (initiatedBy.automated=true), Succeeded 14:20:11 UTC. Khoảng cách 7 giây chưa chứng minh có webhook.

15/15 Synced và Healthy. 11 Application bật automated.enabled, selfHeal, tắt prune. Config, Monitoring, Loki và Tempo giữ thủ công. platform-alloy-dev dùng chart 1.16.0, ServerSideApply=true. Lần sync chart gần nhất vẫn là 11/12 02:45:13 UTC, phù hợp với việc chỉ đổi policy. DaemonSet monitoring-alloy 3/3 Ready, cả ba Pod 2/2, không restart mới sau merge.

Qua ClusterIP lấy từ kubectl -n monitoring get svc loki tempo, truy vấn Tempo /api/search trong khoảng 14:20:11–14:22:23 UTC có 25 trace trong mẫu giới hạn 25, gồm Gateway và ba backend. Loki ban đầu có log nền tảng nhưng chưa có dòng blogapp-dev. Đếm log từ lúc sync cho thấy cả năm Pod ứng dụng chưa phát sinh dòng nào. GET /?check=alloy-pr54 qua Service blog-client:8080 trả 200. Log Pod và Loki /loki/api/v1/query_range đều tìm thấy đúng một dòng với marker này trong namespace blogapp-dev. Không force sync. Tiếp theo 2.3 kiểm tra delivery GitHub và endpoint webhook. Chưa thử self-heal bằng drift.

## 12/12/2026 — 2.2 Alloy auto-sync (draft PR, chưa merge)

[GitOps #54](https://github.com/Vinh5905/blog-gitops/pull/54), nhánh feat/alloy-auto-sync, head 7270e1d. PR #53 đóng khi đổi tên nhánh. [CI #54](https://github.com/Vinh5905/blog-gitops/actions/runs/48984267652) đạt trong 52 giây. Chỉ platform-alloy-dev thêm automated.enabled và selfHeal, giữ prune=false và ServerSideApply=true. [Chính sách năm Application](https://github.com/Vinh5905/blog-gitops/blob/7270e1dc47151a7ccaa43395ac29201db8787b10/docs/platform-auto-sync.md) ghi lý do giữ config, monitoring, Loki và Tempo thủ công.

Render chart 1.16.0 trước và sau trùng từng byte. Alloy v1.22.0 validate đạt và từ chối thuộc tính giả. Lint, render, HPA, dashboard và 29 ca alert đạt local. [Helm render gate](https://github.com/Vinh5905/blog-gitops/actions/runs/48983750082) đạt trong 45 giây. HTTPS push bị từ chối do token thiếu workflow, đã dùng SSH đúng tài khoản và giữ nguyên origin.

Chưa thay đổi cluster. Sau merge kiểm tra root theo SHA merge, Alloy theo chart và policy, DaemonSet, log Loki và trace Tempo trước khi nghiệm thu 2.2d.

## 12/12/2026 — 2.1 Đối chiếu chính sách Argo CD

13:49:54 UTC, qua SSM trên control plane dev, đọc kubectl -n argocd get applications.argoproj.io -o json. So sánh spec.syncPolicy.automated, spec.source.targetRevision và status.sync.revision với manifest GitOps 317c20b trong bootstrap/dev, environments/dev và platform/applications/dev. Cả 15 Application Synced/Healthy. Các nguồn main cùng revision 317c20b, các chart khớp version ghim. Không có auto-prune.

| Application | Git hoặc chart | Đồng bộ và selfHeal |
|---|---|---|
| platform-root-dev | main | Tự động, có |
| blogapp-dev | main | Tự động, có |
| blogapp-dev-config | main | Thủ công, không |
| platform-namespaces-dev | main | Tự động, có |
| platform-monitoring-config-dev | main | Tự động, có |
| platform-certificates-dev | 1.2.16 | Tự động, có |
| platform-cluster-autoscaler-dev | 9.61.0 | Tự động, có |
| platform-ingress-dev | 42.4.0 | Tự động, có |
| platform-metrics-dev | 3.14.0 | Tự động, có |
| platform-rollouts-dev | 2.43.11 | Tự động, có |
| platform-storage-dev | 2.68.0 | Tự động, có |
| platform-alloy-dev | 1.16.0 | Thủ công, không |
| platform-loki-dev | 21.6.5 | Thủ công, không |
| platform-monitoring-dev | 94.2.2 | Thủ công, không |
| platform-tempo-dev | 3.2.1 | Thủ công, không |

blogapp-dev có RespectIgnoreDifferences=true và bỏ qua /spec/replicas của Rollout api-gateway-server cùng /spec/selector/rollouts-pod-template-hash trên Service trong blogapp-dev. Đây là đối chiếu cấu hình, chưa thử drift, webhook hoặc polling. Bước 2.2 rà lý do giữ thủ công cho config, chart và PVC. Giữ promote Green thủ công.

## 12/12/2026 — 1.10e Tổng kết Backup & DR và điểm tiếp tục

| Phạm vi | Bằng chứng | Giới hạn |
|---|---|---|
| RDS | PITR riêng, 18 phút 34 giây đến available, mốc A/B, Flyway, ghi/rollback và smoke đạt. Kiểm lại DescribeDBSnapshots không còn snapshot automated của blogapp-dev-dr-20261212. | Chưa đo RPO/RTO toàn hệ thống. |
| Kubernetes | Snapshot etcd, PKI và encryption config đã mã hóa GPG, tải lại từ S3 và khớp SHA-256. | Tạm hoãn restore cô lập và lịch tự động. Không có bản mới nếu không chủ động chạy. |
| Terraform | Đọc phiên bản foundation cũ, so sánh serial 34–36, có [runbook](runbooks/03-terraform-state-recovery.md). | Chưa thử plan cô lập hoặc phục hồi backend. |
| Git và SOPS | Đọc main của ba repo, CMP Healthy, bản GPG tải lại giải mã khớp khóa gốc. [Runbook](runbooks/04-sops-recovery.md) qua bash -n và thử SHA-256, GPG, SOPS, cài khóa với dữ liệu giả, S3 mô phỏng và HOME tạm. | Chưa thử khóa thật trên máy mới hay dựng lại CMP. |

Tiếp theo 2.1 đối chiếu [chính sách GitOps](https://github.com/Vinh5905/blog-gitops/blob/main/docs/platform-auto-sync.md) với Application đang chạy. Kiểm tra auto-sync, selfHeal, prune và revision từng app trước khi thay đổi. Giữ promote Green thủ công. Các mục DR còn mở cần xem lại khi nghiệm thu cuối.

## 12/12/2026 — 1.10c–d Sao lưu khóa SOPS và kiểm chứng bản tải lại (đạt)

Người giữ khóa đã chạy scripts/backup-sops-dev.sh trên Mac. Trong sops/20261212T133355Z/, HeadObject xác nhận blogapp-dev.agekey.gpg (263 byte) và file .sha256 (89 byte) dùng SSE-S3 AES256, cả hai VersionId khớp kết quả upload. Script tải lại hai file, kiểm SHA-256 đạt và giải mã qua pipe, cmp xác nhận trùng từng byte với khóa gốc. Chưa thử giải mã secrets.enc.yaml trên máy mới. Giữ mật khẩu GPG độc lập với bucket và chuyển qua kênh riêng cho người được phép.

Troubleshooting trên Mac mới cài GPG. Nếu thiếu ~/.gnupg và báo No agent running trước Destination, lần chạy này chưa upload. Script đã bổ sung kiểm tra terminal, tạo GNUPGHOME mặc định với quyền 0700 nếu thiếu và gọi gpgconf --launch gpg-agent. Đã xác nhận agent 2.5.24 và thử AES256 với chuỗi giả qua loopback. Chạy lại trong Terminal đã thành công.

Cài GnuPG 2.5.24 trên Mac, xác nhận bucket backup dev bật versioning, SSE-S3, chặn public, chưa có object dưới sops/. Người giữ khóa chạy bash scripts/backup-sops-dev.sh từ repo infra và nhập mật khẩu GPG riêng trong pinentry. Script tải lên duy nhất file GPG và SHA-256 dưới sops/<UTC>/, tải lại, kiểm checksum và giải mã qua pipe để so với bản gốc. Chỉ kết luận đạt khi thấy PASS cuối.

Nếu lỗi sau khi in Destination, kiểm tra hai object trước khi chạy lại. Người phục hồi cần quyền đọc đúng hai object, nhận mật khẩu qua kênh riêng và kiểm tra checksum trước khi giải mã vào thư mục mode 0700 với umask 077. Không chia sẻ công khai. Prefix riêng không tự hạn chế quyền đã có trên toàn bucket.

## 12/12/2026 — 1.10b Trạng thái Argo CD và CMP (chỉ đọc)

13:23 UTC, qua SSM trên control plane dev, kiểm tra kubectl -n argocd get pods -l app.kubernetes.io/name=argocd-repo-server và kubectl -n argocd get applications.argoproj.io blogapp-dev-config bằng JSONPath. repo-server và blogapp-helm-sops đều Ready, 0 restart. Theo Pod spec, CMP mount argocd-cmp-age ở chế độ chỉ đọc.

Application dùng blog-gitops/main, environments/dev, plugin blogapp-helm-sops-v1. Reconcile lúc 13:22:29 UTC, revision 317c20b khớp Git ở 1.10a, Synced/Healthy, không có condition lỗi. status.resources ghi nhận 5 ConfigMap và 7 Secret Synced. Lần sync Succeeded gần nhất kết thúc 29/11/2026 05:57:48 UTC. Không ép fetch, render hay sync mới, không đọc Secret. Chưa kiểm chứng giải mã từ bản sao khóa độc lập. Tiếp theo 1.10c dự phòng khóa SOPS ngoài Mac và cluster.

## 12/12/2026 — 1.10a Kiểm tra quyền đọc Git và metadata SOPS trên Mac

Chạy GIT_TERMINAL_PROMPT=0 git ls-remote --exit-code origin refs/heads/main trong từng repo. SHA khớp HEAD cục bộ của blog-infra cb6fcd2, blog-gitops 317c20b và blog_app_microservices 757822d. Kiểm tra này chỉ xác nhận đọc ref từ Mac. Thay đổi chưa commit không nằm trong SHA đó.

Trong blog-gitops, path_regex của .sops.yaml khớp environments/dev/secrets.enc.yaml. So sánh tập recipient age công khai bằng grep -Eo 'age1[a-z0-9]{58}' rồi sort -u và shasum -a 256 cho kết quả trùng nhau. stat xác nhận file khóa dev trên Mac có mode 0600. Không mở khóa riêng, chưa giải mã hay kiểm tra MAC. Tiếp theo kiểm tra Argo CD đọc repo và trạng thái render của Application config, không xuất Secret.

## 12/12/2026 — 1.9d Runbook phục hồi Terraform state

Đã thêm [runbook](runbooks/03-terraform-state-recovery.md) cho foundation, gồm kiểm tra S3 VersionId, thử plan với backend local, xử lý mất state, sai phiên bản và lỗi KMS. Đã kiểm tra cú pháp Bash. 1.9b–c mới kiểm chứng truy xuất và so sánh, chưa chạy plan cô lập hoặc ghi phục hồi. Tiếp theo kiểm tra SOPS và quyền đọc repo theo phạm vi được phép.

## 12/12/2026 — 1.9c Đối chiếu ba phiên bản foundation (đạt phần so sánh)

Đọc theo VersionId như 1.9b trong bộ nhớ. Xác nhận cùng lineage, serial hiện hành 36. So sánh theo module, mode, type, name và index_key, đối chiếu ID và thuộc tính mà không ghi giá trị state vào log.

| Serial | Instance do Terraform quản lý | Data source instances | Outputs |
|---|---:|---:|---:|
| 34 | 140 | 30 | 32 |
| 35 | 148 | 36 | 34 |
| 36 | 148 | 36 | 34 |

34 → 35 thêm 7 tài nguyên S3 backup và aws_iam_role_policy.control_plane_backup_upload, 6 data source và 2 outputs bucket. Không mất địa chỉ hay đổi ID chung. Thuộc tính khác ở ingress control plane, ingress/egress worker và latest_restorable_time của RDS. Đây là khác biệt trong state, chưa xác định nguyên nhân thay đổi rule.

35 → 36 giữ nguyên toàn bộ địa chỉ, ID, thuộc tính và outputs. Bản 35 có thêm 211 khối resources không chứa instance, chưa có check_results. Bản 36 có trạng thái kiểm tra pass và unknown. Chênh lệch dung lượng không chứng minh thiếu tài nguyên.

Giữ 36. Nếu bản hiện hành hỏng, 35 là ứng viên để thử trên bản sao cô lập, cần đối chiếu với AWS và plan trước khi phục hồi. Bản 34 thiếu ánh xạ 8 tài nguyên backup dù AWS có thể vẫn giữ chúng. Chưa thực hiện restore hoặc ghi backend.

## 12/12/2026 — 1.9b Đọc lại phiên bản cũ của foundation (đạt)

Sau STS dev, dùng ListObjectVersions với Prefix dev/foundation.tfstate trên bucket trong foundation/backend.hcl, lọc đúng Key để loại file khóa. Trong 36 phiên bản, chọn bản liền trước IsLatest, gọi GetObject theo VersionId trong bộ nhớ AWS MCP. Đối chiếu VersionId, số byte với Size, parse JSON và kiểm tra resources là danh sách. Bản serial 35 đọc được qua SSE-KMS, 452572 byte, format 4, Terraform 1.16.5. Không ghi file state vào repo, không push state hoặc apply.

Hai serial 35 và 36 (hiện hành, 407213 byte) cùng mốc 12:03:41 UTC. Khi trùng giây, dùng VersionId và IsLatest để phân biệt. Đọc đối chiếu thêm cho thấy serial 32–36 cùng lineage và đều dùng SSE-KMS. Serial 34 lúc 20:31:31 UTC ngày 01/12 là mốc cũ hơn để so sánh. Chưa chọn bản rollback. Tiếp theo 1.9c so sánh địa chỉ tài nguyên, nhất là khả năng bản 35 là trạng thái trung gian.

## 12/12/2026 — 1.9a Kiểm tra metadata Terraform state

Tạm dừng automation sau 1.8a và tiếp tục hoãn restore Kubernetes. Phạm vi đã kiểm chứng là backup thủ công, upload và tải lại bộ GPG. Giữ mật khẩu GPG và các khóa age riêng. Chưa có lịch tự động.

Sau khi xác nhận STS dev, kiểm tra bucket state bằng GetBucketVersioning, ListObjectVersions và HeadObject tại Singapore. Versioning Enabled, không có delete marker hiện hành cho ba state. Số phiên bản tại thời điểm kiểm tra và mã hóa của bản hiện hành:

| Key | Phiên bản | Mã hóa |
|---|---:|---|
| bootstrap/state.tfstate | 1 | SSE-KMS |
| dev/foundation.tfstate | 36 | SSE-KMS |
| dev/cluster.tfstate | 43 | SSE-S3 (AES256) |

Bootstrap chưa có bản trước để quay lại. Backend cluster đã init cục bộ có encrypt=true và không đặt kms_key_id, trong khi bootstrap/state/main.tf khai báo mặc định bucket là KMS. Chưa thay đổi backend. Chỉ kiểm metadata, chưa kiểm quyền giải mã hoặc restore. Bước sau thử đọc phiên bản foundation vào môi trường tách biệt, đối chiếu lineage, serial và tài nguyên, không ghi đè state dev.

## 12/12/2026 — 1.8a Khóa age cho backup tự động (đạt trên Mac)

Dùng age-keygen -o tạo riêng etcd.agekey và recovery.agekey trong ~/.config/blogapp/backup/dev/ ngoài repo (thư mục 0700, file 0600). Chỉ lưu khóa công khai do age-keygen in ra trong ansible/files/k8s-backup/{etcd,recovery}.recipient. Không dùng khóa SOPS. Từ root repo đã thử mã hóa và giải mã dữ liệu mẫu cho cả hai cặp:

```bash
set -o pipefail
for k in etcd recovery; do
  printf 'backup-test-%s' "$k" | age -R "ansible/files/k8s-backup/$k.recipient" | age -d -i "$HOME/.config/blogapp/backup/dev/$k.agekey"
  echo
done
```

Giữ bản dự phòng khóa riêng ở nơi an toàn độc lập với Mac trước khi phụ thuộc vào backup tự động. Không tạo lại đè khóa cũ. Bản GPG trước đây vẫn cần mật khẩu riêng.

Tiếp theo 1.8b viết script. Mục tiêu chạy mỗi 24 giờ, bỏ qua khi control plane tắt, không tự bật hoặc thay đổi quy trình shutdown/resume. Báo lỗi khi máy đang chạy nhưng backup thất bại. Giữ bộ hợp lệ gần nhất khi dev tắt lâu. Chưa triển khai lịch.

## 12/12/2026 — Tạm hoãn 1.7e (restore cô lập)

Dừng ở bản backup thủ công 20261212T102340Z đã kiểm tra tải lại từ S3. Chưa dựng DR Lab hoặc nghiệm thu restore. Cần giữ mật khẩu GPG đã dùng cho từng file. Snapshot gốc còn trên control plane ở lần kiểm tra gần nhất.

Theo [mục 6.2](04-nghiem-thu-va-van-hanh.md), còn lập lịch theo RPO và cảnh báo từ ngoài cluster khi backup lỗi hoặc quá hạn. Chưa triển khai lịch tự động. Đề xuất cho các lần sau là mã hóa bằng khóa công khai riêng cho từng nhóm và giữ khóa giải mã ngoài cluster. Chưa chốt công cụ hoặc tần suất.

## 12/12/2026 — 1.7d.3 Upload và tải lại backup Kubernetes (đạt)

Kiểm tra đúng account dev, control plane Online, bucket trống và versioning Enabled. Cả 4 PutObject có VersionId và SHA-256 khớp. Trên Mac dùng profile blogapp-dev tải từng object vào bộ nhớ, cả 4 SHA-256 khớp bản nguồn và 2 manifest khớp tên file cùng digest. Snapshot GPG 9.602.461 byte, recovery GPG 21.081 byte, checksum lần lượt 78 và 91 byte. Không upload etcd.db gốc. Chưa thử restore hoặc kiểm tra phân quyền đọc riêng.

### Cách thực hiện và troubleshooting

Trên Mac đặt CP_ID theo EC2 đang Online rồi chạy aws ssm start-session --target "$CP_ID" --region ap-southeast-1 --profile blogapp-dev. Trong SSM chạy sudo -i rồi đặt B theo output k8s_backup_bucket_name và ACCOUNT theo tài khoản dev đã xác minh. Control plane báo aws: command not found nên dùng Boto3 1.34.46 có sẵn. Dưới đây là lệnh đã tham số hóa. Dừng nếu checksum sai. Nếu gặp 412, kiểm tra object đã tồn tại trước khi thử lại.

```bash
export B ACCOUNT ID=20261212T102340Z
cd "/var/backups/kubernetes/$ID" && sha256sum -c etcd.db.gpg.sha256 recovery-keys.tar.gz.gpg.sha256
```

```bash
python3 - <<'PY'
import os,boto3,base64,hashlib
from pathlib import Path
s=boto3.Session(region_name="ap-southeast-1")
assert s.get_credentials().method=="iam-role"
arn=s.client("sts").get_caller_identity()["Arn"]
assert arn.startswith(f"arn:aws:sts::{os.environ['ACCOUNT']}:assumed-role/blogapp-dev-control-plane/")
c=s.client("s3")
def guard(params,**kw):
    params["headers"]["If-None-Match"]="*"
c.meta.events.register("before-call.s3.PutObject",guard)
for prefix,name in [("etcd","etcd.db.gpg"),("recovery","recovery-keys.tar.gz.gpg")]:
    for f in (name,name+".sha256"):
        data=Path(f).read_bytes()
        h=base64.b64encode(hashlib.sha256(data).digest()).decode()
        out=c.put_object(Bucket=os.environ["B"],Key=f"{prefix}/{os.environ['ID']}/{f}",Body=data,ChecksumSHA256=h)
        print(f,out["VersionId"],out["ChecksumSHA256"]==h)
PY
sha256sum etcd.db.gpg recovery-keys.tar.gz.gpg etcd.db.gpg.sha256 recovery-keys.tar.gz.gpg.sha256
```

Trên Mac đặt lại B và thay KEY lần lượt bằng từng đường dẫn object. So sánh kết quả với SHA-256 trên EC2.

```bash
set -o pipefail
aws s3 cp "s3://$B/$KEY" - --profile blogapp-dev --region ap-southeast-1 --only-show-errors | shasum -a 256
```

## 12/12/2026 — 1.7d.2d Đã apply S3 backup và IAM trên dev

Đối chiếu STS, backend dev/foundation.tfstate, workspace default và bản sao cấu hình foundation với checkout. Chạy terraform validate, terraform plan -var-file=dev.tfvars -input=false -lock-timeout=30s -out="$p". Kiểm tra terraform show -json "$p" đúng 7 tài nguyên S3, 1 inline policy, 2 outputs mới và đúng bucket, role trước khi terraform apply "$p". Kết quả 8 added, 0 changed, 0 destroyed. Xóa plan tạm. Chạy lại plan với -detailed-exitcode trả 0, No changes.

AWS xác nhận bucket từ output k8s_backup_bucket_name bật versioning, chặn public cả 4 cờ, SSE-S3 AES256, BucketOwnerEnforced, từ chối HTTP và hủy multipart chưa hoàn tất sau 1 ngày. GetRolePolicy xác nhận blogapp-dev-k8s-backup-upload trên blogapp-dev-control-plane chỉ cấp s3:PutObject theo 4 mẫu đã định. Chưa kiểm tra quyền tổng hợp hoặc truyền file. Tiếp theo 1.7d.3 kiểm tra checksum, upload, tải lại và đối chiếu.

## 12/12/2026 — 1.7d.2c Outputs và plan foundation (chưa apply)

Thêm k8s_backup_bucket_name và k8s_backup_bucket_arn vào outputs.tf. Kiểm tra fmt các file backup và outputs. Trên bản sao foundation dùng profile blogapp-dev, workspace default, terraform init -backend-config=backend.hcl -lockfile=readonly -input=false, terraform validate và terraform plan -var-file=dev.tfvars -input=false -lock-timeout=30s. Plan toàn phần thêm 7 tài nguyên S3 và 1 policy IAM, 2 outputs mới, không sửa hoặc xóa tài nguyên. File plan kiểm tra tạm đã xóa.

Drift so với state gồm ingress của control_plane, ingress và egress của worker, latest_restorable_time của RDS. Plan không ghi thay đổi vào các tài nguyên này. Chưa xác định nguyên nhân khác biệt rule. Chạy lại và kiểm tra plan trước khi apply.

## 12/12/2026 — 1.7d.2b Khai báo quyền upload (chưa apply)

Thêm terraform/environments/dev/foundation/k8s-backup-iam.tf. Policy blogapp-dev-k8s-backup-upload trên role control plane chỉ cấp s3:PutObject cho hai tên file GPG và hai checksum theo prefix etcd/ và recovery/. Mẫu ID ????????T??????Z giới hạn độ dài và vị trí T, Z. Cần kiểm tra ngày giờ và nội dung mã hóa ở phía upload. Dùng s3api put-object cho từng file để tránh yêu cầu thêm quyền multipart.

terraform fmt -check đạt. Sandbox không tải được schema provider AWS và Random, chạy lại terraform validate ngoài sandbox trên bản sao foundation đã tắt backend thì đạt. Kiểm tra mẫu đường dẫn cục bộ đạt 4 ca khớp và 8 ca loại. Chưa xác minh quyền tổng hợp trên AWS, chưa plan, apply hay upload.

## 12/12/2026 — 1.7d.2a Khai báo bucket backup (chưa apply)

Thêm terraform/environments/dev/foundation/k8s-backup-storage.tf với module S3 5.17.0 theo thiết kế bên dưới. Chưa cấp quyền IAM hoặc upload. terraform fmt -check k8s-backup-storage.tf đạt. Khi init gặp lỗi DNS registry.terraform.io trong sandbox, chạy lại với quyền mạng trên bản sao foundation bằng terraform init -backend=false -input=false -lockfile=readonly rồi terraform validate, cả hai đạt. Chưa chạy plan.

## 12/12/2026 — 1.7d.2 Thiết kế S3 cho bài thử (đề xuất, chưa triển khai)

Bucket SSM transfer hết hạn sau một ngày và tắt versioning. Đề xuất bucket S3 Standard riêng trong foundation, chặn public và HTTP, BucketOwnerEnforced, SSE-S3, versioning, force_destroy=false. Tách etcd/<backup-id>/ và recovery/<backup-id>/, chỉ tải lên hai file GPG và checksum tương ứng. Control plane chỉ được ghi vào các đường dẫn dự kiến. Tách quyền đọc snapshot và bộ khóa, rà quyền IAM thực tế trước khi áp dụng. Giữ bộ thử đầu tiên đến khi nghiệm thu, chỉ tự hủy multipart chưa xong sau một ngày. Chốt lịch, thời hạn giữ bản hiện hành và phiên bản cũ trước khi tự động hóa.

## 12/12/2026 — 1.7d.1 Mã hóa snapshot etcd cục bộ (đạt)

Trong thư mục backup 20261212T102340Z, sha256sum -c etcd.db.sha256 báo OK. Chạy gpg --symmetric --cipher-algo AES256 --no-symkey-cache --output etcd.db.gpg etcd.db rồi gpg --no-symkey-cache --decrypt etcd.db.gpg | cmp - etcd.db với pipefail. Cả hai trả 0, dữ liệu giải mã trùng từng byte với snapshot gốc. Tạo checksum bằng sha256sum etcd.db.gpg > etcd.db.gpg.sha256 và kiểm tra bằng sha256sum -c etcd.db.gpg.sha256, kết quả OK.

Bản gốc 39M và bản GPG 9.2M cùng một snapshot. Gói recovery-keys.tar.gz.gpg 21K chứa PKI và cấu hình mã hóa riêng. Hai file GPG mode 0600. Các bản vẫn trên control plane, chưa upload hoặc thử restore cô lập.

## 12/12/2026 — 1.7c Sao lưu PKI và cấu hình mã hóa cục bộ (đạt)

Trong phiên SSM trên control plane, command -v tìm thấy gpg, openssl và tar trong /usr/bin, không thấy age trong PATH. du -sh báo pki/ 96K và encryption/ 12K dưới /etc/kubernetes. Cả 10 tệp kiểm tra bằng test -s đều tồn tại và khác rỗng (ba cặp CA, sa.key, sa.pub, encryption-config.yaml và secrets.key).

Trong shell root có umask 077 và set -o pipefail, chạy từ thư mục khác với thư mục nguồn:

```bash
tar -C /etc/kubernetes -czf - pki encryption | gpg --symmetric --cipher-algo AES256 --no-symkey-cache --output "$BACKUP_DIR/recovery-keys.tar.gz.gpg"
gpg --no-symkey-cache --decrypt "$BACKUP_DIR/recovery-keys.tar.gz.gpg" | tar -C /etc/kubernetes -dzf -
```

Kiểm tra ngay echo $? sau từng pipeline. Lần mã hóa thành công và lần giải mã đối chiếu đều trả 0, tar không báo khác biệt. Archive 21K, root:root, mode 0600. Trong thư mục backup, chạy sha256sum recovery-keys.tar.gz.gpg > recovery-keys.tar.gz.gpg.sha256 rồi sha256sum -c recovery-keys.tar.gz.gpg.sha256, cả hai lượt kiểm đều OK. Chưa thử phục hồi trên máy riêng.

**Troubleshooting**

- SSM hết phiên làm mất biến và hàm shell. Vào lại đúng control plane, sudo -i, đặt lại BACKUP_ID=20261212T102340Z và BACKUP_DIR="/var/backups/kubernetes/$BACKUP_ID" cho lượt này. Kiểm tra thư mục và checksum cũ trước khi tiếp tục. Đặt lại export GPG_TTY=$(tty), umask 077 và set -o pipefail.
- Lần đầu GPG báo problem with the agent: Timeout rồi Operation cancelled. Kiểm tra file đích trước khi thử lại, tránh ghi đè bản có sẵn. Lần hai cùng lệnh thành công. Chưa xác định nguyên nhân timeout. Chỉ nhập mật khẩu qua hộp thoại GPG.

## 12/12/2026 — 1.7b Tạo và kiểm tra snapshot etcd cục bộ (đạt)

Đối chiếu volumeMounts với volumes.hostPath của Pod qua kubectl get pod. etcd-data dùng chung /var/lib/etcd giữa Pod và host. Thư mục đích /var/backups/kubernetes/20261212T102340Z được tạo bằng install -d -m 700 trên host, root:root, không mount vào Pod. ID là thời điểm chuẩn bị thư mục.

Từ phiên SSM root, chạy etcdctl_dev snapshot save "$SNAPSHOT_TMP" qua Pod với SNAPSHOT_TMP=/var/lib/etcd/snapshot-20261212T102340Z.db. Hai mốc shell 10:27:26–10:27:39 UTC gồm cả thời gian nhập lệnh. Log ghi lưu thành công lúc 10:27:31 UTC, tải mất 343,82 ms. Chạy kubectl exec -n kube-system "$ETCD_POD" -- etcdutl snapshot status "$SNAPSHOT_TMP" cho hash 8217c6c9, revision 1295846, 1084 keys, 41 MB (39 MiB), version 3.6.0.

Chạy chmod 600 "$SNAPSHOT_TMP" rồi mv -n "$SNAPSHOT_TMP" "$BACKUP_DIR/etcd.db". Trong thư mục đích, sha256sum etcd.db > etcd.db.sha256 rồi sha256sum -c etcd.db.sha256 trả về etcd.db: OK. Snapshot còn trên control plane, chưa mã hóa bổ sung, chưa sao lưu ra ngoài hoặc thử restore.

## 12/12/2026 — 1.7a Kiểm tra Kubernetes trước backup (đạt)

Trong phiên SSM tương tác trên control plane, chạy sudo -i và export KUBECONFIG=/etc/kubernetes/admin.conf. Theo ảnh kết quả kubectl get nodes -o wide và kubectl -n kube-system get pods -l component=etcd -o wide, cả ba node v1.36.6 Ready. Một Pod etcd 1/1 Running, 19 lần restart, lần gần nhất cách 17 giờ. Manifest etcd.yaml ghi registry.k8s.io/etcd:3.6.8-0 và endpoint https://127.0.0.1:2379. du -sh /var/lib/etcd báo 406M cho cả thư mục, df -h báo còn 9.9G.

Nếu command -v etcdctl và command -v etcdutl không in đường dẫn như lần này, kiểm tra từng công cụ bằng kubectl exec trong container etcd trước khi cân nhắc cài thêm. Trong Pod etcd, etcdctl và etcdutl đều là 3.6.8. Qua mTLS trên loopback, endpoint health báo healthy (22,93 ms). endpoint status báo DB 41 MB, dùng 15 MB, quota 2,1 GB, Raft index và applied index cùng 1551315, không có lỗi. member list có một member started làm leader, alarm list trống.

Qua ls -lah và kubeadm certs check-expiration, PKI Kubernetes và etcd có mặt, các khóa riêng thuộc root, mode 0600. Chứng chỉ được liệt kê hết hạn 04/11/2027, ba CA hết hạn 01/11/2036. Manifest kube-apiserver trỏ đến pki/sa.key, pki/sa.pub và encryption/encryption-config.yaml dưới /etc/kubernetes. Thư mục encryption mode 0700, encryption-config.yaml và secrets.key mode 0600. Lọc tên trường cho thấy provider secretbox cho Secrets. Chưa kiểm chứng từng bản ghi hoặc khả năng giải mã sau restore. Chưa tạo snapshot.

## 12/12/2026 — 1.6b Dọn tài nguyên PITR (còn kiểm snapshot)

09:56:18 UTC, sau khi đối chiếu account, region, ID tài nguyên, tag Temporary và Purpose, gọi DeleteDBInstance cho blogapp-dev-dr-20261212 với SkipFinalSnapshot=true và DeleteAutomatedBackups=true. Gỡ hai rule TCP 3306 tạm theo ID bằng RevokeSecurityGroupEgress và RevokeSecurityGroupIngress. Sáu rule còn lại giữ nguyên. 09:58:14 UTC không còn DB thử hay ENI gắn nhóm DR. DeleteSecurityGroup và DescribeSecurityGroups xác nhận nhóm blogapp-dev-dr-rds đã xóa.

10:01:09 UTC, nguồn blogapp-dev available và backup active. DescribeDBInstanceAutomatedBackups theo ID tài nguyên đích trả DBInstanceAutomatedBackupNotFound nhưng DescribeDBSnapshots còn một snapshot automated available của đích. Chưa xác nhận hết phí lưu trữ. Kiểm lại bằng lệnh dưới đây, kỳ vọng danh sách rỗng. Không đổi retention nguồn.

```bash
aws rds describe-db-snapshots --profile blogapp-dev --region ap-southeast-1 --db-instance-identifier blogapp-dev-dr-20261212 --query 'DBSnapshots[].[SnapshotType,Status]' --output json
```

## 12/12/2026 — 1.5f Smoke ứng dụng trên bản PITR (PASS)

09:53:21–09:54:01 UTC trên Mac. Chạy tạm năm image theo digest từ release-values.yaml (source e947c8b) trong mạng Docker riêng. Xác minh chứng chỉ endpoint blogapp-dev-dr-20261212 qua SSM 13307. Ba backend dùng JDBC VERIFY_IDENTITY, CA Singapore, mật khẩu runtime qua SOPS và stdin, JWT tạm, Flyway tắt. Frontend chỉ lắng nghe qua cổng loopback do Docker cấp.

Từ repo nguồn, chạy `BLOG_URL="$url" bash scripts/smoke-test.sh` với url lấy từ docker port của frontend tạm. Bốn service Java sẵn sàng lúc 09:53:54. Script exit 0 lúc 09:54:01 UTC. Frontend, hai tài khoản đăng ký/đăng nhập, tạo đọc bài và bình luận, JWT sai 401, xóa chéo 403 và chủ sở hữu xóa dữ liệu thử đều đạt. Bài này kiểm luồng ghi mới. Mốc A/B đã được kiểm riêng bằng SQL.

Đã dọn năm container và mạng tạm, kiểm lại docker ps -a và docker network ls theo tên dr-. Hai tài khoản smoke còn trên bản thử. Chưa dọn RDS DR và rule/SG tạm. Không chuyển traffic dev.

## 12/12/2026 — 1.5e Ghi và rollback SQL, chuẩn bị smoke ứng dụng

Ảnh DBeaver của người vận hành xác nhận UPDATE có điều kiện UUID đích, ID 30 và tiêu đề ban đầu cập nhật đúng một dòng lúc 09:47:21 UTC. SELECT thấy DR-WRITE-TEST và sau rollback thấy lại DR-TEST-A-BEFORE-RESTORE. Đạt kiểm tra SQL trên bản thử.

Đã kiểm tra từ Mac và từ container tạm bằng openssl s_client -starttls mysql qua cổng 13307, CA Singapore và -verify_hostname với endpoint DR. Cả hai xác minh đúng hostname, TLS 1.3. Khi chạy smoke dùng mạng Docker riêng, ba tài khoản runtime, JDBC VERIFY_IDENTITY, Flyway tắt, JWT riêng và frontend chỉ bind loopback. Chạy scripts/smoke-test.sh với BLOG_URL trỏ frontend tạm, ghi kết quả signup/login, post/comment, 401, 403 và cleanup. Script giữ hai tài khoản thử trên đích. Đã chạy thành công ở bước 1.5f.

## 12/12/2026 — 1.6a Tổng hợp diễn tập RDS

Đạt kiểm tra dữ liệu mốc A/B tại thời điểm PITR 08:25:53 UTC. Từ lúc bắt đầu 08:40:51 đến khi quan sát DB available 08:59:25 là 18 phút 34 giây. Chưa có mốc sự cố giả lập được xác định riêng để kết luận RPO, smoke đạt lúc 09:54:01 UTC. Khoảng 1 giờ 13 phút 10 giây kể từ lúc bắt đầu gồm cả thời gian thao tác thủ công, chưa xác định RTO từ sự cố. Người vận hành xác nhận qua DBeaver rằng checksum Flyway khớp giữa nguồn và đích trên cả ba schema, mọi dòng success=1. Đã kiểm SQL và smoke ở mục 1.5e–1.5f. Dọn tài nguyên thử sau nghiệm thu.

## 12/12/2026 — 1.5d Đối chiếu nguồn và bản PITR (đạt)

Ảnh LEFT JOIN trên hai phiên DBeaver cho thấy server_uuid khác nhau. Giờ hiển thị ngày 12/12 trên nguồn và kết quả đối chiếu theo ID của tài khoản thử được ghi dưới đây.

| Bài | Giờ tạo bài | ID bài / bình luận | Nguồn | Bản PITR |
|---|---|---|---|---|
| A | 08:24:38 | 30 / 31 | Có cả hai | Có cả hai |
| B | 08:26:46 | 31 / 32 | Có cả hai | Không có cả hai |

Truy vấn riêng bảng bình luận ở 1.5c xác nhận không có bình luận B trên đích. Kết quả JOIN xác nhận bình luận A vẫn trỏ đúng bài 30.

**Troubleshooting DBeaver.** Ảnh tiếp theo vẫn cùng UUID và chỉ có A. Trên Mac, `lsof -nP -iTCP:13306 -iTCP:13307` cho thấy cả hai cổng LISTEN nhưng DBeaver chỉ có phiên ESTABLISHED qua 13307. Kiểm cổng 13306 trên connection nguồn, mở SQL Editor mới từ chính connection đó rồi chạy lại JOIN. Ảnh mới đã xác nhận nguồn có B.

## 12/12/2026 — 1.5c Dữ liệu mốc trên bản phục hồi

Bốn ảnh DBeaver do người vận hành cung cấp cho thấy tài khoản thử ID 55 enabled=1, bài A ID 30 lúc 08:24:38 và bình luận A ID 31 lúc 08:25:11 theo giờ hiển thị. Bình luận có post_id=30. Hai truy vấn lọc theo tác giả chỉ trả về A, không thấy B. Đã lưu kết quả dạng chữ, lược bỏ username và UUID.

**Troubleshooting.** Truy vấn tổng hợp trả 1/1/0/0/0 vì so sánh bằng với mã bình luận trong khi dữ liệu A có thêm tiền tố `test comment `. Đọc toàn bộ nội dung để tìm mã, đối chiếu post_id với bài tương ứng. Chạy trên cả hai connection sau khi thay username mẫu.

```sql
SELECT @@server_uuid AS server_uuid, p.id, p.title, c.post_id, c.content,
       UNIX_TIMESTAMP(c.created_at) AS comment_epoch
FROM postdb.post p
LEFT JOIN commentdb.`comment` c ON c.post_id = p.id AND c.username = p.username
WHERE p.username = '<username_thử>'
ORDER BY p.id, c.id;
```

Chờ đối chiếu nguồn có A và B, UUID hai kết nối, checksum Flyway và kiểm tra nghiệp vụ. Nếu giờ hiển thị là UTC, bình luận A cách mốc PITR 42 giây. Khoảng này chưa cho biết RPO thực tế. Thời gian 18 phút 34 giây chỉ tính tới khi quan sát DB available.

## 12/12/2026 — 1.5b Kiểm bảng và lịch sử Flyway

Ảnh SHOW TABLES từ DBeaver xác nhận userdb có user, role, user_role, postdb có post, commentdb có comment. Cả ba có flyway_schema_history. Người vận hành báo version và success khớp kỳ vọng (user V1/V2, post và comment V1). Chưa đối chiếu checksum với nguồn. Tiếp theo đếm riêng user, từng bài và bình luận A/B trên hai connection, kiểm post_id của bình luận A.

## 12/12/2026 — 1.5a Troubleshooting TLS trên DBeaver (đã kết nối lại)

DBeaver báo `Connections using insecure transport are prohibited while --require_secure_transport=ON.` MySQL từ chối phiên chưa mã hóa. Chưa xác nhận đúng đích hoặc thông tin đăng nhập. Giữ yêu cầu TLS của RDS. Kiểm tra tunnel đến endpoint DR, bật SSL cho connection DR với CA RDS Singapore, xác minh hostname khi dùng tên DNS đích. Sau khi kết nối, kiểm `SHOW SESSION STATUS LIKE 'Ssl_cipher';` có giá trị và đối chiếu server_uuid. Người vận hành đã kết nối và truy vấn được bảng. Chưa nhận kết quả cipher và UUID.

## 12/12/2026 — 1.4c–1.4d Đã phục hồi RDS và kiểm cấu hình

Giờ UTC. Người vận hành ghi bắt đầu 08:40:51. CloudTrail ghi RestoreDBInstanceToPointInTime lúc 08:41:40. DescribeEvents lúc 08:53:20 xác nhận blogapp-dev-dr-20261212 phục hồi từ blogapp-dev đúng mốc 08:25:53. Backup đích hoàn tất 08:57:46. Người vận hành ghi nhận available lúc 08:59:25, sau 18 phút 34 giây từ mốc bắt đầu và 17 phút 45 giây từ API. Đây là thời gian tới lúc quan sát, chưa đo RTO nghiệp vụ.

09:00:25 UTC, DescribeDBInstances xác nhận hai DB available, endpoint khác nhau. Đích private, Single-AZ, db.t4g.micro MySQL 8.4.11, gp3 20 GiB, cùng khóa KMS, subnet group blogapp-dev, parameter group in-sync, chỉ gắn nhóm DR active. DescribeInstanceInformation ghi nhận automation Online. Bước 1.5 kiểm kết nối qua SSM và TLS, dữ liệu A/B, Flyway rồi mới nghiệm thu nghiệp vụ. Bản thử vẫn tồn tại.

## 12/12/2026 — 1.4b Đã cấu hình MySQL cho nhóm DR

08:37:39 UTC, ap-southeast-1. Sau khi kiểm account, VPC và ba nhóm qua AWS MCP, RevokeSecurityGroupEgress gỡ outbound mặc định khỏi blogapp-dev-dr-rds. AuthorizeSecurityGroupIngress chỉ cho TCP 3306 từ blogapp-dev-automation. AuthorizeSecurityGroupEgress thêm đúng chiều automation tới DR trên cùng cổng.

DescribeSecurityGroupRules trước và sau xác nhận DR có một inbound, không có outbound. Mọi rule cũ của automation và DB nguồn giữ nguyên. Chưa restore hoặc thử kết nối. Khi dọn, xác minh hai đầu và mô tả `Temporary MySQL for BlogApp DR drill 20261212`, gỡ egress tạm của automation trước khi xóa nhóm DR. Giữ egress tới DB nguồn.

## 12/12/2026 — 1.4a Đã tạo nhóm bảo mật RDS thử

08:36:11 UTC tại ap-southeast-1. Qua AWS MCP, GetCallerIdentity xác nhận account dev, DescribeDBInstances lấy VPC của blogapp-dev. DescribeSecurityGroups xác nhận đúng nhóm automation và chưa có nhóm thử cùng tên. CreateSecurityGroup tạo `blogapp-dev-dr-rds` trong VPC đó. Đọc lại theo ID bằng DescribeSecurityGroups xác nhận đủ 5 tag (Name=blogapp-dev-dr-rds, Project=blogapp, Environment=dev, Purpose=dr-drill, Temporary=true), inbound rỗng và outbound mặc định mọi giao thức tới 0.0.0.0/0.

Bước 1.4b còn giới hạn outbound và cho phép TCP 3306 từ automation sang nhóm thử. Egress 3306 hiện tại của automation chỉ tới nhóm DB nguồn. Chưa restore. Khi dọn, gỡ rule tạm theo ID trước khi xóa nhóm thử.

## 12/12/2026 — 1.3 Chuẩn bị dữ liệu mốc PITR

Mã bài thử `dr20261212082255`, thời điểm đích `2026-12-12T08:25:53Z` (15:25:53 giờ Việt Nam). Khi đối chiếu userdb, dùng username thực tế do người vận hành cung cấp riêng. Mã bài thử không phải username.

Người vận hành xác nhận đã tạo tài khoản, bài và bình luận A trước mốc, bài và bình luận B sau mốc. Lúc 08:32:48 UTC ngày 12/12, DescribeDBInstanceAutomatedBackups trả active, cửa sổ từ 11/12 08:30:51 đến 12/12 08:30:51 UTC. Mốc đã nằm trong cửa sổ. Kiểm lại ngay trước PITR. Kỳ vọng bản phục hồi có tài khoản và A, không có B. Chưa đối chiếu DB.

## 12/12/2026 — 1.2 Thiết kế PITR cô lập và dự toán

Đã đọc AWS bằng STS GetCallerIdentity và RDS DescribeDBInstances ở ap-southeast-1. Nguồn blogapp-dev available, MySQL 8.4.11, db.t4g.micro, Single-AZ, gp3 20 GiB, private, subnet group blogapp-dev, parameter group in-sync. Kiểm lại trên Mac với profile và region của bước 1.1.

```bash
aws rds describe-db-instances --db-instance-identifier blogapp-dev --query 'DBInstances[0].[DBInstanceClass,EngineVersion,StorageType,AllocatedStorage,MultiAZ,PubliclyAccessible,DBSubnetGroup.DBSubnetGroupName,DBParameterGroups]' --output json
```

- Dự kiến tạo blogapp-dev-dr-<UTC> cùng cấu hình, subnet group và parameter group nguồn, kiểm KMS và TLS. Chỉ gắn SG riêng cho đích. Theo foundation/security-groups.tf, SG DB gốc cho phép cả worker. Kiểm SG live trước khi tạo, chỉ cho TCP 3306 từ SG automation và thêm egress tương ứng trên automation nếu cần. Không đổi endpoint dev.
- Dùng SSM qua automation host đến endpoint mới, xác thực TLS đúng hostname. Trước khi ghi, đối chiếu endpoint và server UUID với nguồn. Kiểm dữ liệu mốc, Flyway trên userdb/postdb/commentdb trước khi chạy ứng dụng thử riêng, tắt migration và tích hợp bên ngoài. Chỉ kiểm SQL chưa đủ đo RTO nghiệp vụ.
- AWS Price List GetProducts AmazonRDS Singapore Single-AZ MySQL On-Demand và APS1-RDS:GP3-Storage ngày 12/12. Ước tính USD/giờ = 0,025 + 20 × 0,138 / 730 ≈ 0,02878. Hai giờ ≈ 0,058 USD, chưa gồm thuế, CPU credit vượt mức, truyền dữ liệu, backup và dịch vụ phụ. Đây là dự toán, chưa tạo tài nguyên.
- Người chạy đặt mốc rà soát sau 2 giờ. Sau thử, lưu kết quả, kiểm đúng ID đích, dọn bản thử, rule tạm và SG riêng, kiểm snapshot/backup còn lại và xác nhận nguồn không đổi. Tiếp theo chuẩn bị dữ liệu mốc và kiểm lại RestoreWindow trước PITR.

## 12/12/2026 — 1.1 Kiểm tra backup RDS trước khi phục hồi

Lúc 07:36:13 UTC, AWS MCP đọc đúng account dev, ap-southeast-1. STS GetCallerIdentity và các API bên dưới xác nhận blogapp-dev MySQL available, mã hóa bật, KMS Enabled, retention 1 ngày, automated backup active. RestoreWindow từ 11/12 07:30:51 đến 12/12 07:30:51 UTC năm 2026. Điểm cuối cách lúc kiểm 5 phút 22 giây. Có 5 snapshot automated available đã mã hóa, mới nhất 10/12 20:28:11 UTC. Dùng RestoreWindow để chọn giờ PITR, kiểm lại ngay trước thử. Chưa kiểm quyền giải mã thực tế, restore hay đo RPO/RTO.

Lệnh tương đương để kiểm lại từ Terminal trên Mac. Dừng nếu account khác dev. Xem trạng thái DB, khoảng thời gian phục hồi, các bản chụp và trạng thái khóa theo thứ tự.

```bash
export AWS_PROFILE=blogapp-dev AWS_REGION=ap-southeast-1 AWS_PAGER=""
aws sts get-caller-identity --query Account --output text
aws rds describe-db-instances --db-instance-identifier blogapp-dev --query 'DBInstances[0].[DBInstanceStatus,Engine,BackupRetentionPeriod,StorageEncrypted,LatestRestorableTime]'
aws rds describe-db-instance-automated-backups --db-instance-identifier blogapp-dev --query 'DBInstanceAutomatedBackups[].{Status:Status,Window:RestoreWindow}'
aws rds describe-db-snapshots --db-instance-identifier blogapp-dev --query 'DBSnapshots[].[SnapshotType,Status,SnapshotCreateTime,Encrypted]' --output table
rds_key_id=$(aws rds describe-db-instances --db-instance-identifier blogapp-dev --query 'DBInstances[0].KmsKeyId' --output text)
aws kms describe-key --key-id "$rds_key_id" --query KeyMetadata.KeyState --output text
```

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
