# Checklist chụp minh chứng BlogApp Dev · Nhóm 11

**132 mục thu thập · 77 ưu tiên chính (P1) · 55 bổ trợ (P2).** Chỉ chụp và bàn giao ở bước này. Số mục là danh sách lựa chọn để lưu tư liệu. Khi viết báo cáo sẽ chọn ảnh rõ nhất cho từng mục §, ghép các cặp liên quan và loại ảnh trùng. Chương 1 là lý thuyết. Phạm vi thực nghiệm chỉ có Dev.

## Chia người và thứ tự mở máy

| Đợt | Nơi chụp | P1 / tổng | Gợi ý phụ trách |
|---|---|---:|---|
| A | GitHub, GHCR và SonarQube Cloud | 9 / 22 | Người 1 |
| B | AWS Console · tài nguyên và cấu hình | 11 / 24 | Người 2 |
| C | Cloudflare · cấu hình và lịch sử | 9 / 11 | Người 3 |
| D | Kho minh chứng cũ và Slack | 10 / 16 | Cả nhóm |
| E | AWS và Cloudflare · xác nhận dịch vụ đang chạy | 5 / 6 | Codex |
| F | Kubernetes · một phiên SSM trên control plane | 12 / 19 | Codex |
| G | Argo CD và Argo Rollouts | 5 / 9 | Codex |
| H | BlogApp → Grafana · theo cùng một yêu cầu | 6 / 14 | Codex |
| I | Cửa sổ đặc biệt · tải, scale và phát hành | 10 / 11 | Cả nhóm |

1. **Khi Dev tắt** chia A–D làm song song. Người có quyền thực hiện phần tương ứng. Tìm ảnh I trong kho cũ ngay lúc làm D. Giữ các tab cấu hình để quay lại.
2. **Khi Dev đã sẵn sàng** chụp E và F trước, sau đó G và H song song. Người chụp web báo giờ cho người theo dõi log. Quay lại C11 sau đăng nhập. Nếu thời gian hạn chế, ưu tiên ảnh runtime P1 trước.
3. **Trước khi kết thúc phiên** đối chiếu ảnh theo mã, báo mục còn thiếu cho người điều phối. Việc bật/tắt máy theo lịch của nhóm. Không tạo thêm tài nguyên để chụp.
4. **Khi bàn giao** ghi tên người phụ trách từng đợt ở bảng trên. Đánh dấu `[x]` sau khi lưu, che dữ liệu và kiểm tra ảnh. Nếu thiếu, giữ `[ ]` và ghi lý do cuối dòng như “hết retention”, “thiếu quyền”, “chưa thử”. Nếu dùng chung ảnh, ghi “dùng ảnh G01” thay vì chụp lại.

## Quy cách để ghép báo cáo

- Lưu PNG theo đợt, ví dụ `minh-chung/A/A01.png`, `minh-chung/D/D07a.png`, `D07b.png`. Nếu nhiều lần chạy, thêm cùng hậu tố như `I01-load01.png` và `I02-load01.png`. Chỉ gửi bản đã che, không đưa ảnh thô vào Git.
- Chụp vùng nội dung đủ rộng để đọc tiêu đề, tên tài nguyên, môi trường, trạng thái, chú giải, đơn vị và trục giờ. Ưu tiên màn hình từ 1440 px, phóng chữ terminal. Chia ảnh dài thay vì thu nhỏ. Không ghép trạng thái khác thời điểm thành một kết quả.
- Che bằng khối đặc và xuất lại ảnh phẳng. Ẩn mật khẩu, cookie, JWT, QR, khóa, token, email, thông tin cá nhân, ID tài khoản, IP và endpoint nội bộ. Không chụp Secret, tệp state, kubeconfig, headers hoặc toàn bộ biến môi trường. Giữ SHA, phần digest và mã đối chiếu đủ để nối ảnh.
- Ghi thời gian UTC ở phiếu riêng để truy vết. Không cần viết ngày tháng lên ảnh. Không ép số liệu mới khớp số liệu lịch sử. Chụp đúng trạng thái và ghi sai khác.
- Các đường dẫn giao diện là gợi ý theo chức năng. Nếu menu đổi, tìm theo tên dịch vụ hoặc tên đối tượng. Mỗi dòng ghi đường đi trước, phần cần giữ trong khung hình ở dòng ↳.

## A · GitHub, GHCR và SonarQube Cloud

**Không cần bật Dev.** Mở [Source](https://github.com/Vinh5905/blog_app_microservices), [Infra](https://github.com/Vinh5905/blog-infra), [GitOps](https://github.com/Vinh5905/blog-gitops). Chọn một release có publish thực sự, ghi tên module, SHA nguồn, digest và PR vào phiếu cuối. Ưu tiên cùng một module xuyên suốt A → G.

- [x] **A01** · P2 · §2.2 — Source → Code → thư mục gốc<br>
  ↳ Các module, migrations, compose.yaml.

- [x] **A02** · P2 · §2.2 — Infra → Code → thư mục gốc<br>
  ↳ Terraform, Ansible và runbook.

- [x] **A03** · P2 · §2.2 — GitOps → Code → environments → dev<br>
  ↳ Application, values và release-values, chỉ danh sách tệp.

- [x] **A04** · P1 · §4.1 — [Actions](https://github.com/Vinh5905/blog_app_microservices/actions) → Backend CI → run đã publish → Summary<br>
  ↳ SHA, nhánh, kết quả và sơ đồ phụ thuộc các job, mở rộng nếu cần.

- [x] **A05** · P1 · §4.1 — Cùng run → job backend → bước Maven verify<br>
  ↳ Tên module, số test, lỗi và BUILD SUCCESS, tránh log biến môi trường.

- [x] **A06** · P2 · §4.1 — Cùng run → frontend → test và build<br>
  ↳ Số test và trạng thái build React.

- [ ] **A07** · P1 · §4.1 — [SonarQube Cloud](https://sonarcloud.io/) → Projects → dự án tương ứng → Overview · Gateway Passed, coverage 85,7%. Thiếu tên nhánh trên Overview. blog-client chưa phân tích.<br>
  ↳ Nhánh, Quality Gate, coverage và issues. Ghi rõ New Code hay Overall.

- [x] **A08** · P2 · §4.1 — Cùng run → Gitleaks secret gate → kết quả<br>
  ↳ Phạm vi quét và tổng kết đã che dữ liệu.

- [ ] **A09** · P1 · §4.1 — Cùng run → Trivy → Summary · Gate enforce có 0 blocking findings trong đoạn chụp. Chưa hiện bảng severity đầy đủ.<br>
  ↳ Đối tượng quét, mức nghiêm trọng và kết quả gate.

- [x] **A10** · P2 · §4.1 — Source → Actions → trivy-release-rescan.yml → run<br>
  ↳ Image đã phát hành được quét lại, kết quả theo digest.

- [x] **A11** · P1 · §4.2 — Run publish → job xuất bản → Summary<br>
  ↳ Tên image, SHA và digest sau push.

- [x] **A12** · P2 · §4.1 — Run publish → bước ký và tạo chứng thực<br>
  ↳ Kết quả cosign, SBOM và provenance nếu có. Chụp riêng nếu khác job.

- [x] **A13** · P1 · §4.2 — GitHub → Vinh5905 → Packages → image của module → Versions → phiên bản<br>
  ↳ Tên gói GHCR và digest khớp A11, phân biệt index và image theo nền tảng.

- [x] **A14** · P1 · §4.2 — GitOps → Pull requests → Closed → PR cập nhật digest → Files changed<br>
  ↳ PR merged, module, thay đổi digest cũ và mới trong release-values.yaml.

- [x] **A15** · P2 · §4.2 — GitOps → Code → đúng commit của PR → environments/dev/release-values.yaml<br>
  ↳ Digest ứng dụng và migration, kiểm tra tệp trước khi chụp.

- [x] **A16** · P1 · §4.3 — GitOps → Actions → run của PR → Summary<br>
  ↳ Kết quả render Helm, kiểm tra manifest và các gate hiện có.

- [x] **A17** · P2 · §4.3 — GitOps → Settings → Webhooks → Recent Deliveries → push main<br>
  ↳ Tên sự kiện, mã phản hồi và giờ. Chỉ người có quyền, ẩn headers, chữ ký và payload.

- [x] **A18** · P2 · §4.4 — GitOps → environments/dev/secrets.enc.yaml → đoạn ngắn<br>
  ↳ Chỉ dấu ENC và sops, che giá trị, không giải mã.

- [x] **A19** · P1 · §3.1 — Infra → Actions → terraform-validate.yml → run<br>
  ↳ Kết quả validate từng root, không dùng để kết luận đã apply.

- [ ] **A20** · P2 · §3.1 — Infra → Actions → checkov.yml → Summary · Có summary Checkov, thiếu phân tách soft fail.<br>
  ↳ Kết quả, phạm vi và kiểm tra bắt buộc phân biệt với soft fail.

- [x] **A21** · P2 · §3.2 — Infra → Actions → ansible.yml → Summary<br>
  ↳ Kiểm tra playbook, tách khỏi PLAY RECAP thực thi.

- [x] **A22** · P2 · §3.6 — Infra → Actions → backup-tests.yml → Summary<br>
  ↳ Các kiểm thử logic backup.

## B · AWS Console · tài nguyên và cấu hình

**Chụp được khi EC2 tắt nếu tài nguyên còn tồn tại.** [AWS Console](https://console.aws.amazon.com/) → đúng tài khoản Dev → Singapore (ap-southeast-1). Lọc blogapp-dev. IAM dùng chung toàn tài khoản. Giữ tab EC2, ASG, RDS và Target Groups cho đợt E.

- [x] **B01** · P1 · §2.3 — VPC → Your VPCs → VPC Dev → Resource map<br>
  ↳ Hai AZ, subnet public/private, route table, IGW và NAT.

- [x] **B02** · P2 · §2.3 — VPC → Route tables → bảng của subnet private → Routes<br>
  ↳ Đường mặc định ra NAT và route nội bộ.

- [x] **B03** · P1 · §2.3 — EC2 → Load Balancers → ALB Dev → Listeners and rules<br>
  ↳ HTTP, HTTPS, chứng chỉ và đích chuyển tiếp.

- [ ] **B04** · P2 · §2.3 — EC2 → Security Groups → nhóm ALB → Inbound rules · Đã che địa chỉ nguồn. Danh sách có thể bị cắt.<br>
  ↳ Cổng và phạm vi nguồn Cloudflare, ghi nếu danh sách bị cắt.

- [x] **B05** · P2 · §2.3 — Certificate Manager → Certificates → chứng chỉ gắn ALB<br>
  ↳ Domain, Issued và trạng thái sử dụng.

- [ ] **B06** · P1 · §3.3 — EC2 → Auto Scaling Groups → từng nhóm worker → Details · Hai ASG đang có desired 0. Cột AZ chưa hiện đủ.<br>
  ↳ Tên nhóm, AZ, min/desired/max của hai nhóm.

- [x] **B07** · P1 · §3.3 — ASG → Instance management → Lifecycle hooks<br>
  ↳ Tên hook, transition, timeout và default result.

- [x] **B08** · P2 · §3.3 — EC2 → Launch Templates → template của ASG → Versions<br>
  ↳ Phiên bản được dùng, AMI và loại máy. Tránh User data.

- [x] **B09** · P2 · §3.3 — EventBridge → Rules → rule launch worker → Targets<br>
  ↳ Liên kết sự kiện ASG với SSM Automation.

- [x] **B10** · P1 · §3.3 — Systems Manager → Automation → Executions → lần join thành công → Steps<br>
  ↳ Trạng thái từng bước và thời lượng. Không chụp input hay log join token.

- [x] **B11** · P1 · §3.5 — IAM → Identity providers → OIDC của Dev<br>
  ↳ Issuer và audience STS.

- [x] **B12** · P2 · §3.5 — IAM → Roles → role Autoscaler hoặc EBS CSI → Trust relationships<br>
  ↳ Điều kiện sub giới hạn namespace và ServiceAccount, aud. Che ID tài khoản.

- [x] **B13** · P2 · §3.5 — CloudFront → Distributions → bản ghi OIDC → General<br>
  ↳ Domain OIDC và trạng thái phân phối.

- [x] **B14** · P1 · §3.1 — S3 → bucket state → các prefix bootstrap/foundation/cluster thực có<br>
  ↳ Tên key của từng state, chỉ danh sách. Ghi riêng root có backend khác.

- [x] **B15** · P2 · §3.1 — S3 → bucket state → Show versions → chọn một key<br>
  ↳ Các phiên bản của cùng key, không mở nội dung.

- [x] **B16** · P1 · §3.6 — S3 → bucket backup Kubernetes → scheduled/etcd → một ID<br>
  ↳ Tên file mã hóa và checksum, kích thước.

- [x] **B17** · P1 · §3.6 — Cùng bucket → scheduled/recovery → cùng ID<br>
  ↳ Gói recovery đã mã hóa và checksum.

- [x] **B18** · P1 · §3.6 — Cùng bucket → scheduled/markers → cùng ID<br>
  ↳ Marker _SUCCESS của đúng bộ B16–B17.

- [x] **B19** · P2 · §3.6 — Cùng bucket → sops → một lần sao lưu<br>
  ↳ Tên bản sao khóa đã mã hóa và checksum, không tải về.

- [x] **B20** · P2 · §3.6 — Bucket backup → Management → Lifecycle rules<br>
  ↳ Phạm vi prefix, thời hạn và trạng thái.

- [x] **B21** · P1 · §3.6 — CloudWatch → Alarms → lọc backup → chọn alarm → Graph<br>
  ↳ Tên, metric, ngưỡng, trạng thái và cửa sổ thời gian thực.

- [x] **B22** · P2 · §3.6 — EventBridge → Scheduler → Schedules → lịch giám sát → target Lambda<br>
  ↳ Chu kỳ kiểm tra marker, phân biệt với lịch tạo backup.

- [x] **B23** · P2 · §3.6 — RDS → Databases → instance Dev → Maintenance & backups<br>
  ↳ Retention và cửa sổ có thể khôi phục.

- [ ] **B24** · P2 · §5.4 — EC2 → Snapshots → lọc snapshot Grafana nếu còn · Singapore không có snapshot tại lúc kiểm tra.<br>
  ↳ Trạng thái, dung lượng và nguồn. Ảnh này chỉ chứng minh có snapshot.

## C · Cloudflare · cấu hình và lịch sử

**Không cần bật cụm để xem cấu hình.** [Cloudflare](https://dash.cloudflare.com/) → todicode.tech. Nếu menu khác, tìm theo tên chức năng. Chuyển sang Zero Trust một lần ở C06. Không mở màn hình cài connector.

- [x] **C01** · P1 · §2.5 — DNS → Records → lọc blogapp-dev và oidc<br>
  ↳ Hostname ứng dụng Proxied, OIDC DNS only theo trạng thái thật.

- [x] **C02** · P2 · §2.5 — SSL/TLS → Overview và Edge Certificates<br>
  ↳ Chế độ TLS đang dùng và phạm vi chứng chỉ.

- [x] **C03** · P1 · §2.5 — Security → Security rules → Custom rules<br>
  ↳ Tên rule, hành động và trạng thái WAF.

- [x] **C04** · P1 · §2.5 — Security rules → Rate limiting rules → rule login<br>
  ↳ Path, cách đếm, ngưỡng, cửa sổ và hành động.

- [x] **C05** · P1 · §5.2 — Security → Events → lọc hostname và rule đã ghi nhận<br>
  ↳ Một sự kiện chặn thật, action, path và thời gian. Che IP, dùng lịch sử nếu còn.

- [x] **C06** · P2 · §2.5 — Zero Trust → Integrations → Identity providers<br>
  ↳ Google đã cấu hình, chỉ danh sách.

- [x] **C07** · P1 · §2.5 — Access controls → Applications<br>
  ↳ Ba hostname Argo CD, Grafana, Rollouts.

- [x] **C08** · P1 · §2.5 — Applications → argocd-dev → Policies → policy Allow<br>
  ↳ Điều kiện email và phạm vi áp dụng, che email.

- [x] **C09** · P1 · §2.5 — Cùng ứng dụng → Login methods và MFA<br>
  ↳ Google, yêu cầu MFA hiệu lực và thời hạn. Phân biệt thời hạn phiên Access.

- [x] **C10** · P1 · §2.5 — Networks → Connectors → Cloudflare Tunnels → blogapp-dev-dashboards → Published application routes<br>
  ↳ Ba dashboard và route webhook giới hạn đường dẫn, che chi tiết bí mật.

- [x] **C11** · P1 · §5.2 — Insights & Logs → Access logs → lọc ứng dụng · 3 Allowed cho Argo CD, Grafana và Rollouts. 0 Blocked trong 24 giờ.<br>
  ↳ Allowed và Blocked cùng ứng dụng nếu có. Có thể quay lại sau E, che danh tính.

## D · Kho minh chứng cũ và Slack

**Tìm trước khi bật máy.** Tìm trong thư mục ảnh nhóm, terminal đã lưu, lịch sử chạy và [runbook](https://github.com/Vinh5905/blog-infra/tree/main/docs/runbooks). Chỉ dùng ảnh gốc đúng lần thử. Nếu chỉ còn văn bản, ghi nguồn vào phiếu, không dựng lại terminal.

- [ ] **D01** · P1 · §3.1 — Log triển khai → Terraform → cuối lần apply thành công · Chưa tìm thấy ảnh gốc.<br>
  ↳ Root, Apply complete và số thay đổi. Không để lộ outputs.

- [ ] **D02** · P1 · §3.2 — Log automation host → Ansible → PLAY RECAP · Chưa tìm thấy ảnh gốc.<br>
  ↳ Tên playbook, nhóm host, ok/changed/failed/unreachable.

- [ ] **D03** · P2 · §3.2 — Nhật ký dựng cụm → kubeadm hoặc playbook → tác vụ init và join · Chưa tìm thấy ảnh gốc.<br>
  ↳ Trạng thái hoàn thành, bỏ toàn bộ lệnh join chứa token.

- [ ] **D04** · P1 · §4.6 — Slack → #blogapp-dev-alerts → tìm PostService → FIRING · Ảnh người dùng. FIRING PostService, không thấy giờ bắt đầu của PostService.<br>
  ↳ Tên rule, workload, giờ bắt đầu và triệu chứng.

- [ ] **D05** · P1 · §4.6 — Cùng kênh → RESOLVED của D04 · RESOLVED đọc được là CommentService, chưa khớp PostService. Không chụp thêm Slack theo yêu cầu.<br>
  ↳ Cùng rule và workload, thời điểm phục hồi.

- [ ] **D06** · P1 · §5.4 — Runbook 05 → ảnh RDS PITR → instance tạm · Chưa tìm thấy ảnh gốc.<br>
  ↳ Đích riêng, trạng thái và mốc phục hồi, che endpoint.

- [ ] **D07** · P1 · §5.4 — Runbook 05 → kết quả SQL trước sự cố và sau phục hồi chọn lọc · Chưa tìm thấy ảnh gốc.<br>
  ↳ Số hàng và đối chiếu nội dung bảng thử, tách thành a/b.

- [ ] **D08** · P2 · §5.4 — DBeaver → ảnh hai kết nối đã lưu → kết quả JOIN bài viết và bình luận · Chưa tìm thấy ảnh gốc.<br>
  ↳ Ca A/B riêng, phân biệt server bằng nhãn, che UUID và username. Không dùng thay ca 1.000 dòng.

- [ ] **D09** · P1 · §5.4 — Runbook 07 → ảnh snapshot → etcdutl snapshot status và SHA-256 · Chưa tìm thấy ảnh gốc.<br>
  ↳ Revision, total keys, kích thước và OK, đúng lần diễn tập.

- [ ] **D10** · P1 · §5.4 — Runbook 07 → ảnh sau phục hồi control plane · Chưa tìm thấy ảnh gốc.<br>
  ↳ Marker ConfigMap đã trở lại, node/Pod Ready và HTTPS sau restore, ghép cùng ID D09.

- [ ] **D11** · P2 · §5.4 — Runbook 06 → khôi phục EBS Grafana khác AZ · Chưa tìm thấy ảnh gốc.<br>
  ↳ AZ nguồn/đích, checksum và kiểm tra SQLite, tách a/b.

- [ ] **D12** · P2 · §5.4 — Runbook 08 → lịch sử marker → CloudWatch hoặc thông báo · Chưa tìm thấy ảnh gốc.<br>
  ↳ Một chu kỳ cảnh báo và trở lại bình thường nếu có.

- [ ] **D13** · P1 · §5.5 — [Troubleshooting](https://github.com/Vinh5905/blog-gitops/tree/main/docs/troubleshooting) → sự cố có nêu trong 5.5 → log gốc · Chưa tìm thấy ảnh gốc.<br>
  ↳ Triệu chứng cụ thể, ví dụ lỗi alias truststore.

- [ ] **D14** · P1 · §5.5 — Cùng hồ sơ D13 → PR sửa → log chạy lại · Chưa tìm thấy ảnh gốc.<br>
  ↳ Dòng sửa liên quan và kết quả hết lỗi.

- [ ] **D15** · P2 · §5.2 — Nhật ký kiểm tra Cloudflare → thử rate limit đã lưu · Chưa tìm thấy ảnh gốc.<br>
  ↳ Chuỗi phản hồi, method và cửa sổ thử. Nếu là OPTIONS phải ghi đúng OPTIONS.

- [ ] **D16** · P2 · §5.2 — Nhật ký xác minh ALB → so sánh qua proxy và truy cập trực tiếp · Chưa tìm thấy ảnh gốc.<br>
  ↳ Kết quả hai đường trong cùng cấu hình, ghi giới hạn của phép thử.

## E · AWS và Cloudflare · xác nhận dịch vụ đang chạy

**Một lần bật Dev cho E–H.** Phối hợp người vận hành theo [trạng thái nguồn](https://github.com/Vinh5905/blog-infra/blob/main/docs/dev-power-state.md). Chờ ứng dụng sẵn sàng, không bật automation host chỉ để chụp. Giữ lại các tab từ B và C.

- [x] **E01** · P1 · §3.2 — EC2 → Instances → lọc Dev · 5 EC2 Running, gồm automation, control plane và 3 worker.<br>
  ↳ Tên, vai trò, trạng thái, Status checks và AZ của control plane và worker. Ghi riêng automation host nếu đang tắt.

- [x] **E02** · P1 · §2.4 — EC2 → Target Groups → nhóm gắn với listener → Targets · Traefik 30080, 3 Healthy ở 2 AZ.<br>
  ↳ Cổng, AZ, trạng thái health check và số đích.

- [x] **E03** · P1 · §2.3 — RDS → Databases → instance Dev → Configuration · MySQL Available, db.t4g.micro, Multi-AZ No.<br>
  ↳ MySQL, lớp máy, trạng thái, Multi-AZ thực tế, che endpoint.

- [x] **E04** · P1 · §2.5 — Cloudflare → Zero Trust → Networks → Connectors → Tunnels · Healthy, 1 replica, 4 ứng dụng.<br>
  ↳ Tên tunnel, Healthy và connector đang kết nối.

- [x] **E05** · P1 · §2.5 — Cửa sổ riêng tư → [Argo CD](https://argocd-dev.todicode.tech) → Access · Phiên riêng chưa có cookie chuyển sang Google cho Cloudflare Access.<br>
  ↳ Trang yêu cầu đăng nhập Google trước khi vào dashboard.

- [x] **E06** · P2 · §2.5 — Sau Google → bước xác minh Access nếu xuất hiện · Màn hình MFA ở phiên khác, chỉ lấy yêu cầu xác minh.<br>
  ↳ Chỉ tiêu đề và yêu cầu MFA. Không chụp QR, mã hay liên kết callback.

## F · Kubernetes · một phiên SSM trên control plane

**Cụm đang chạy.** Dùng khối kết nối bên dưới. Mỗi dòng là một lệnh chỉ đọc trong cùng phiên. Có thể chụp chung hai lệnh ngắn khi chữ đủ lớn. Nếu không có quyền, ghi thiếu quyền và chuyển dòng tiếp.

Trên máy cá nhân, lấy ID hiện tại từ EC2 → Instances → control plane Dev → Instance ID. Dùng ID hiện tại vì control plane đã từng được thay. Mở phiên tương tác một lần.

```bash
aws ssm start-session --target "<INSTANCE_ID_HIEN_TAI>" --region ap-southeast-1 --profile blogapp-dev
```

Thay cả cụm trong dấu nhọn trước khi chạy. Khi vào SSM, chạy lần lượt và kiểm tra đúng cụm Dev trước khi tiếp tục.

```bash
sudo -i
export KUBECONFIG=/etc/kubernetes/admin.conf
kubectl config current-context
kubectl get nodes
```

- [x] **F01** · P1 · §3.2 — `kubectl get nodes -o wide` · 1 control plane và 3 worker Ready. Đã thay hostname bằng nhãn thống nhất và che IP.<br>
  ↳ Vai trò, Ready, phiên bản, hệ điều hành và runtime. Che IP khi chia sẻ.

- [x] **F02** · P1 · §3.2 — `kubectl -n kube-system get pods -o wide` · Bảng rút gọn từ kubectl get pods -o wide.<br>
  ↳ etcd, API server, controller-manager, scheduler, CoreDNS và mạng Pod.

- [x] **F03** · P2 · §3.2 — `kubectl get namespaces`<br>
  ↳ Các namespace nền tảng và ứng dụng.

- [x] **F04** · P1 · §2.4 — `kubectl -n blogapp-dev get pods -o wide`<br>
  ↳ Năm thành phần, readiness và phân bố worker.

- [x] **F05** · P1 · §2.4 — `kubectl -n blogapp-dev get ingress,svc`<br>
  ↳ Host/path nếu có, Service và port, đối chiếu Traefik.

- [x] **F06** · P2 · §2.4 — `kubectl -n blogapp-dev get endpointslices` · Đã che IP đích.<br>
  ↳ Đích của Service active, so với Pod và cổng.

- [x] **F07** · P1 · §3.4 — `kubectl -n blogapp-dev get hpa`<br>
  ↳ Target, CPU, min/max và replica trước tải.

- [x] **F08** · P2 · §3.4 — `kubectl get deploy -A `<br>
  ↳ Tên và số replica sẵn sàng của Cluster Autoscaler và Metrics Server, chỉ chụp dòng cần.

- [x] **F09** · P1 · §3.5 — `kubectl -n kube-system get deploy -o custom-columns=NAME:.metadata.name,SA:.spec.template.spec.serviceAccountName`<br>
  ↳ ServiceAccount của controller khớp trust policy B12.

- [x] **F10** · P2 · §3.5 — GitOps → platform/applications/dev/platform-cluster-autoscaler-dev.yml → tìm AWS_ROLE_ARN<br>
  ↳ Đối chiếu role và cấu hình token với F09 và B12. Che ARN, không mở token.

- [x] **F11** · P1 · §3.6 — `systemctl list-timers --all`<br>
  ↳ Dòng timer backup, lần chạy gần nhất và kế tiếp.

- [x] **F12** · P2 · §3.6 — `kubectl get pvc -A`<br>
  ↳ Tên, Bound, StorageClass và dung lượng, tập trung Grafana và monitoring.

- [x] **F13** · P1 · §2.5 — `kubectl -n cloudflare-tunnel get deploy,pods`<br>
  ↳ Deployment cloudflared, số Pod Ready và trạng thái.

- [x] **F14** · P1 · §4.3 — `kubectl -n argocd get applications.argoproj.io` · 16 Synced, trong đó 15 Healthy và 1 Progressing.<br>
  ↳ Health và sync từng Application với số lượng thật.

- [x] **F15** · P1 · §4.4 — `kubectl -n argocd get deploy argocd-repo-server -o 'custom-columns=NAME:.metadata.name,CONTAINERS:.spec.template.spec.containers[*].name'`<br>
  ↳ Tên sidecar CMP. Đối chiếu trạng thái render ở G, không hiển thị Secret.

- [x] **F16** · P1 · §4.5 — `kubectl -n blogapp-dev get rollouts.argoproj.io`<br>
  ↳ Revision hoặc replica, trạng thái năm workload.

- [x] **F17** · P2 · §4.5 — `kubectl -n blogapp-dev get analysisruns.argoproj.io`<br>
  ↳ Các lần phân tích còn lưu và trạng thái.

- [x] **F18** · P2 · §4.5 — `kubectl -n blogapp-dev get jobs`<br>
  ↳ Migration Job nếu chưa bị dọn. Nếu trống tìm lịch sử sync Argo CD.

- [x] **F19** · P1 · §4.6 — `kubectl -n monitoring get pods` · monitoring-alloy-w2pw6 Pending 0/2. Xem I04.<br>
  ↳ Các thành phần quan sát đang chạy. Kiểm tra namespace khác qua F03 nếu cần.

## G · Argo CD và Argo Rollouts

**Dùng lại phiên Access hợp lệ.** [Argo CD](https://argocd-dev.todicode.tech) → Applications, sau đó [Rollouts](https://rollouts-dev.todicode.tech/rollouts/) → namespace blogapp-dev. Chọn cùng workload với A. Không bấm Sync, Promote, Retry hay Abort để lấy ảnh.

- [x] **G01** · P1 · §4.3 — Applications → danh sách → bỏ lọc · Hai trang, 16 ứng dụng. Alloy Progressing.<br>
  ↳ Tổng số ứng dụng, Health, Sync, chia nhiều ảnh nếu cần.

- [x] **G02** · P2 · §4.3 — Application gốc → Resource tree · Một phần cây platform-root-dev.<br>
  ↳ Các Application con, quan hệ App-of-Apps.

- [x] **G03** · P1 · §4.3 — blogapp-dev → Summary → History and Rollback · main 14a8209. Lần sync gần nhất e550af6. Lịch sử có d24f428 của PR #79.<br>
  ↳ Repo, revision, sync và trạng thái. So với commit merge A14, ghi rõ nếu đã có commit mới.

- [x] **G04** · P2 · §4.3 — Application tự động và một Application thủ công → Details → Sync Policy · platform-root-dev tự động, blogapp-dev-config thủ công.<br>
  ↳ Hai cấu hình đặt cạnh nhau, không đổi thiết lập.

- [x] **G05** · P2 · §4.4 — Application dùng CMP → Summary và kết quả sync · kubectl hiển thị blogapp-helm-sops-v1 Synced và Healthy.<br>
  ↳ Plugin nếu hiển thị, render thành công. Tránh mở manifest Secret.

- [x] **G06** · P1 · §4.5 — blogapp-dev → Sync history → kết quả lần phát hành · Ba Job PreSync đã hoàn tất. Không thấy giá trị sync-wave trong ba Job.<br>
  ↳ Flyway PreSync, thứ tự và kết quả nếu còn.

- [x] **G07** · P1 · §4.5 — Rollouts → workload → Overview · blog-client revision 3 stable và active, hash 57cd9fd645.<br>
  ↳ Revision, ReplicaSet stable, active và preview Service.

- [x] **G08** · P1 · §4.5 — Workload → AnalysisRun → Measurements · Không có AnalysisRun của blog-client trong danh sách. Dùng Gateway revision 2, metric revision-scrape-ready thành công 3 lần qua kubectl.<br>
  ↳ Tên metric, kết quả và trạng thái thực của lần chạy.

- [x] **G09** · P2 · §4.5 — Workload → revision trước → trạng thái sau chuyển phiên bản · ReplicaSet cũ 0 pod. Không thực hiện Promote.<br>
  ↳ Blue đã giảm replica, Green active. Dùng lịch sử nếu có.

## H · BlogApp → Grafana · theo cùng một yêu cầu

**Dev đang chạy, có tài khoản thử.** Mở [BlogApp Dev](https://blogapp-dev.todicode.tech) và [Grafana](https://grafana-dev.todicode.tech). Mở sẵn khoảng thời gian Last 15 minutes. Nếu chỉ có local, đặt hậu tố -local và ghi rõ phạm vi.

Truy vấn Loki gợi ý cho H10. Chọn khoảng giờ của H03 và đối chiếu method, path, trace_id. Dùng bộ lọc nhãn thực tế nếu cấu hình thay đổi.

```logql
{namespace="blogapp-dev", service_name="api-gateway-server"} |= "trace_id="
```

- [ ] **H01** · P1 · §2.1 — BlogApp → trang chủ · Bỏ qua giao diện BlogApp theo yêu cầu.<br>
  ↳ Giao diện, URL HTTPS và danh sách bài nếu có.

- [ ] **H02** · P1 · §5.2 — Đăng nhập bằng tài khoản thử → bài của nhóm → chi tiết · Bỏ qua giao diện BlogApp theo yêu cầu.<br>
  ↳ Bài và bình luận hiển thị sau tải lại. Dùng dữ liệu mẫu có sẵn.

- [ ] **H03** · P2 · §5.2 — DevTools → Network → Fetch/XHR → tải lại bài · Không chụp giao dịch trình duyệt BlogApp. H10–H12 dùng lịch sử.<br>
  ↳ Chỉ bảng method, path, status, duration của request hợp lệ. Ghi UTC để tìm log.

- [x] **H04** · P2 · §5.2 — Cửa sổ riêng tư → API yêu cầu JWT → kết quả thiếu đăng nhập · GET chỉ đọc bằng curl qua SSM, không JWT, HTTP 401.<br>
  ↳ 401 và đường dẫn. Dùng API đọc, không chụp headers.

- [ ] **H05** · P2 · §5.2 — Kết quả smoke đã lưu → kiểm tra quyền sở hữu · Chưa thấy ảnh gốc ca kiểm thử quyền sở hữu.<br>
  ↳ 403 của tài khoản không sở hữu, kết quả hợp lệ của chủ sở hữu. Không xóa bài thật.

- [x] **H06** · P1 · §4.6 — Grafana → Dashboards → BlogApp / Dev Overview · 7 ngày. Khoảng 15 phút đầu không có mẫu HTTP.<br>
  ↳ Khung giờ, số request, lỗi, độ trễ và tên dịch vụ.

- [x] **H07** · P1 · §3.4 — Dashboards → tìm Gateway HPA · Ảnh a trong 30 phút và b trong 7 ngày. Không tạo tải.<br>
  ↳ CPU, mục tiêu và replica. Nếu có cửa sổ tải, lấy thêm I02.

- [x] **H08** · P2 · §4.6 — Explore → Prometheus → chạy truy vấn up · max by (job,pod) của up, cả bốn Java service đều 1.<br>
  ↳ Tên job, instance đã che và trạng thái mẫu, ưu tiên bốn Java service.

- [x] **H09** · P2 · §4.6 — Prometheus nội bộ nếu có quyền → Status → Targets · API targets nội bộ Prometheus qua Kubernetes, 4 đích PodMonitor up.<br>
  ↳ PodMonitor và tình trạng scrape, không công khai cổng mới.

- [x] **H10** · P1 · §4.6 — Grafana → Explore → Loki → lọc gateway bằng truy vấn dưới đây · Log lịch sử 19/12, GET, đường dẫn đọc từ span H11.<br>
  ↳ Dòng request của H03, thời gian, service và trace_id. Nếu không thấy, chọn một request đọc đã ghi thật.

- [x] **H11** · P1 · §4.6 — Từ H10 → View trace hoặc Explore → Tempo → truy vấn Trace ID · GET /api/post/getAllPosts trả 401, 2 dịch vụ, 3 span, 62,81 ms.<br>
  ↳ Cùng ID, cây span Gateway → backend và duration.

- [x] **H12** · P2 · §4.6 — Tempo → Related logs hoặc Split → Loki cạnh Tempo · Related logs trong Split, cùng trace ID.<br>
  ↳ Cùng trace ở hai nguồn, giữ phần ID giống nhau.

- [x] **H13** · P2 · §4.6 — Grafana → Dashboards → Kubernetes → Compute Resources → Namespace · Namespace blogapp-dev. CPU limits không có dữ liệu.<br>
  ↳ CPU/RAM và requests của blogapp-dev.

- [x] **H14** · P2 · §4.6 — Prometheus nội bộ → Alerts hoặc Grafana → Explore → Prometheus → ALERTS · ALERTS nhóm theo tên, trạng thái, mức độ và namespace. Không phải cặp Slack D04–D05.<br>
  ↳ Tên rule và trạng thái nếu có, liên hệ cặp Slack D04–D05.

## I · Cửa sổ đặc biệt · tải, scale và phát hành

**Ưu tiên ảnh cũ. Chỉ chụp mới khi nhóm đang có lịch thử riêng.** Không tạo tải, sự cố, release hoặc khôi phục chỉ để hoàn thành checklist. Người 1 giữ terminal, người 2 giữ Grafana và ASG, người 3 theo dõi Argo. Nếu thiếu người, dùng lịch sử cùng khung giờ. [Hướng dẫn k6](https://github.com/Vinh5905/blog-gitops/blob/main/docs/k6-dev-baseline.md).

I01–I03 chứng minh tải và HPA. I04–I07 chứng minh co giãn worker. Nếu hai bài thử độc lập, dùng hai mã lần chạy khác nhau. Blue và Green đều trên Dev. Ảnh snapshot không đủ để kết luận đã restore hoặc đã đo RPO/RTO.

- [ ] **I01** · P1 · §5.3 — Terminal k6 → cuối bài tải → Summary · Chờ tư liệu đúng lần thử.<br>
  ↳ VU, thời lượng, request, p95, failed, checks. Ghi hostname và lần chạy.

- [ ] **I02** · P1 · §5.3 — Grafana → Gateway HPA → chọn khoảng trước, trong và sau tải · Chờ tư liệu đúng lần thử.<br>
  ↳ Đồ thị CPU và replica tăng rồi giảm, giữ trục giờ.

- [ ] **I03** · P2 · §5.3 — SSM → kubectl -n blogapp-dev describe hpa → Events · Chờ tư liệu đúng lần thử.<br>
  ↳ Lý do và số replica sau mỗi lần rescale.

- [x] **I04** · P1 · §5.3 — SSM → kubectl get events -A --field-selector reason=FailedScheduling · FailedScheduling thật của Alloy. Một node thiếu memory, ba node không khớp NodeAffinity. Không ghép với I05 cũ.<br>
  ↳ Tên Pod và lý do thiếu CPU/RAM hoặc ràng buộc khác, không suy đoán.

- [ ] **I05** · P1 · §5.3 — EC2 → Auto Scaling Groups → nhóm tương ứng → Activity history · Lịch sử ASG do người dùng thay đổi capacity. Chưa đối chiếu được với lần thử autoscaling.<br>
  ↳ Scale-out, capacity cũ/mới, trạng thái và thời gian.

- [ ] **I06** · P1 · §5.3 — SSM → kubectl get nodes → đối chiếu Pod chạy trên worker mới · Chờ tư liệu đúng lần thử.<br>
  ↳ Worker Ready và Pod đã được xếp lịch. Lưu hai ảnh nếu cần.

- [ ] **I07** · P1 · §5.3 — ASG → Activity history → scale-in và danh sách node sau thu hồi · Chờ tư liệu đúng lần thử.<br>
  ↳ Số worker trở về mức nền, cùng lần thử I04–I06.

- [ ] **I08** · P1 · §4.5 — Rollouts → workload đang chờ duyệt → Blue và Green · Chờ tư liệu đúng lần thử.<br>
  ↳ Hai ReplicaSet, active/preview, trạng thái paused và AnalysisRun.

- [ ] **I09** · P1 · §4.5 — Cùng workload sau Promote → Service active và revision · Chờ tư liệu đúng lần thử.<br>
  ↳ Hash mới, Blue giảm sau khoảng chờ, đối chiếu G09.

- [ ] **I10** · P1 · §5.2 — Lịch sử kiểm thử lỗi → AnalysisRun Failed hoặc Aborted · Chờ tư liệu đúng lần thử.<br>
  ↳ Tên workload, revision và nguyên nhân. Phân biệt abort thủ công với phân tích thất bại.

- [ ] **I11** · P1 · §5.2 — PR revert → Rollouts sau phục hồi → kết quả HTTPS · Chờ tư liệu đúng lần thử.<br>
  ↳ Bản active, revision và phản hồi sau xử lý, cùng ca I10.

## Phiếu bàn giao kèm thư mục ảnh

Sao chép bảng này thành `minh-chung/index.md`. Mỗi dòng là một ảnh hoặc một nhóm ảnh cùng sự kiện. Các hàng dưới đây chỉ gợi ý cách nhóm.

| Mã ảnh thực có | Người chụp | UTC / khoảng đo | Nguồn, môi trường | Dấu đối chiếu | Kết quả quan sát, giới hạn |
|---|---|---|---|---|---|
| A04, A11, A13, A14, G03 | | | | SHA nguồn → run → digest → PR → SHA GitOps | |
| H03, H10, H11 | | | | Method, path, trace ID | |
| D04, D05 | | | | Tên rule và workload | |
| B16–B18 | | | | Backup ID | |
| D09–D10 | | | | ID snapshot và marker khôi phục | |
| I01–I03 | | | | Mã bài k6 và Gateway | |
| I04–I07 | | | | Pod, ASG và worker | |

### Trước khi gửi

- Đối chiếu số dòng đã tick với tên file hoặc mã ảnh dùng chung. Kiểm lại ở kích thước đọc bình thường.
- Ghi riêng những mục chỉ có tài liệu hoặc chưa chứng minh được. Không lấy ảnh cấu hình thay kết quả runtime.
- Gửi thư mục đã che kèm index.md và checklist cập nhật. Chưa cần tự đặt số hình, viết chú thích hoặc sửa LaTeX.

