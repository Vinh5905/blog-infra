# blog-infra

[Năm chặng chính thức để chốt dev](docs/ke-hoach-hoan-thien-dev.md) gồm phục hồi dữ liệu, GitOps Automation, truy cập dashboard qua Zero Trust, Cloudflare Security và nghiệm thu tổng hợp.

Repository hạ tầng AWS và bootstrap Kubernetes cho BlogApp, hướng tới môi trường dev dùng **kubeadm trên EC2**.

**Môi trường dev** · [BlogApp](https://blogapp-dev.todicode.tech) · [Bước 11](docs/final-acceptance-dev.md) · [Runbook](docs/runbooks/README.md)

Lần kiểm tra ngày 19/12/2026 ghi nhận một control plane, hai worker Ready ở hai AZ, 60 Pod Ready, 5 PVC Bound và RDS available. [GitOps #83](https://github.com/Vinh5905/blog-gitops/blob/main/docs/github-webhook-dev.md) xác nhận push đến refresh. Số worker và replica có thể thay đổi theo tải.

Trước khi bật lại, đọc [lịch sử nguồn](docs/dev-power-state.md) và kiểm đúng tài khoản, region, backend, ID từ Terraform và AWS. Các thử nghiệm DR có hồ sơ riêng cho [RDS](docs/runbooks/05-rds-pitr-selective-recovery.md), [EBS](docs/runbooks/06-ebs-grafana-cross-az.md) và [control plane](docs/runbooks/07-control-plane-dr.md).

## Kiến trúc tổng quan

![Luồng CI/CD và GitOps của BlogApp trên AWS, triển khai Blue-Green, giám sát và sao lưu](docs/images/blogapp-dev-architecture.png)

[Xem ảnh gốc (4800 × 3100)](docs/images/blogapp-dev-architecture.png) · [Khám phá sơ đồ tương tác](https://vinh5905.github.io/blogapp-architecture/#overview)

## Luồng truy cập và vận hành

- **Ứng dụng** · Cloudflare chuyển HTTPS đến ALB. ALB chuyển HTTP qua NodePort 30080 tới Traefik. Đường dẫn `/api` tới Gateway, các yêu cầu giao diện tới React và Nginx.
- **Quản trị** · Dashboard dùng Cloudflare Access và Tunnel. Kubernetes API dùng [NLB nội bộ](terraform/environments/dev/foundation/api-nlb.tf) trên cổng 6443.
- **Tài nguyên** · [Cấu hình mặc định](terraform/environments/dev/cluster/variables.tf) đặt một worker tối thiểu mỗi AZ. [Mỗi nhóm](terraform/environments/dev/cluster/workers.tf) có tối đa hai worker. Khi dựng theo giai đoạn hoặc tắt dev, số tối thiểu có thể bằng 0.
- **Phục hồi** · [Runbook](docs/runbooks/README.md) tách phục hồi dữ liệu MySQL, volume EBS và trạng thái control plane. Trước khi tắt dev, kiểm tra thời hạn bảo trì của bộ giám sát backup.

## Tài liệu và thứ tự đọc

1. [Kế hoạch hoàn thiện dev và thứ tự hướng dẫn tiếp theo](docs/ke-hoach-hoan-thien-dev.md), cùng [lộ trình tổng thể và cách chia repo](docs/README.md).
2. [Terraform và module Registry](docs/01-terraform.md).
3. [Ansible, kubeadm và worker ASG](docs/02-ansible-kubeadm.md).
4. [GitOps, Argo CD, migration và observability](docs/03-gitops-dev.md).
5. [Nghiệm thu, rollback, backup và vận hành](docs/04-nghiem-thu-va-van-hanh.md).

Các tài liệu bổ trợ được giữ cùng trong `docs/`, gồm [Terraform cho người mới](docs/terraform-cho-nguoi-moi.md) và [bài lab AWS Console](docs/05-thuc-hanh-thu-cong-aws-console.md).

## Ranh giới ba repo

| Repo | Trách nhiệm |
|---|---|
| `blog_app_microservices` | Mã ứng dụng, CI, build/scan/sign image và xuất release candidate. |
| `blog-infra` — repo này | Terraform tạo tài nguyên AWS; Ansible quản OS, containerd, kubeadm, Calico/CCM; bootstrap Argo CD/CMP và worker lifecycle. |
| `blog-gitops` — https://github.com/Vinh5905/blog-gitops | Helm charts/values, image digest được chọn, secret SOPS, platform Applications, dashboards và alerts do Argo CD đồng bộ. |

Tài liệu gốc dùng tên dự kiến `blogapp-infra` và `blogapp-gitops`; tên thực tế hiện nay là **`blog-infra`** và **`blog-gitops`**. Các đường dẫn checkout cũ trong bài thực hành cần đổi sang checkout hiện tại trước khi dùng lệnh. Những đoạn nói “chưa tạo repo” ghi lại trạng thái khi biên soạn, không phải yêu cầu tạo thêm một repo infra.

## Thứ tự triển khai và phạm vi từng chặng

1. **D0–D1:** chốt account/profile, domain, budget và versions; bootstrap S3/KMS remote state, versioning và locking. Bootstrap, foundation và cluster có state key riêng.
2. **D2–D3:** Terraform tạo VPC/subnets, IAM, buckets, RDS, ALB public, NLB API private, automation host, control plane và worker ASG khởi đầu bằng 0. Foundation và cluster là hai root/state riêng; foundation không phụ thuộc ngược cluster.
3. **D4–D6:** Ansible chạy từ automation host qua SSM, cấu hình OS/runtime, kubeadm init, Calico/CCM và workload identity. Hoàn thiện launch workflow trước khi tăng ASG lên hai worker; kiểm DNS, topology, storage và kubelet TLS/resource metrics theo các cổng bootstrap/GitOps.
4. **D7–D9:** bootstrap Argo CD/CMP; GitOps cài platform. Chuẩn bị DB/users và config/secrets trước, chạy migration Jobs rồi triển khai đủ năm workload bằng digest: frontend, gateway, auth, post và comment.
5. **D10–D12** đã có observability, Analysis bốn Java service, HPA Gateway, Cluster Autoscaler, [giám sát backup](docs/runbooks/08-backup-monitoring.md) và [bảo vệ origin](docs/cloudflare-security-dev.md). Đối chiếu từng kết quả với [phiếu nghiệm thu](docs/final-acceptance-dev.md).

~~~mermaid
flowchart LR
  User[Trình duyệt] --> Edge[Cloudflare proxy và WAF] --> ALB[ALB HTTPS] --> T[Traefik]
  T --> UI[React và Nginx]
  T --> GW[API Gateway] --> S[Auth, Post, Comment] --> DB[RDS MySQL]
  Op[Người vận hành] --> Access[Access và MFA] --> Tunnel[Cloudflare Tunnel]
  Tunnel --> Dash[Argo CD, Grafana, Rollouts]
  GH[GitHub push] --> Hook[Webhook HTTPS] --> Tunnel
  Tunnel --> Check[Argo CD kiểm HMAC]
~~~

Dashboard dùng [Access](https://github.com/Vinh5905/blog-gitops/blob/main/docs/cloudflare-tunnel-dev.md). Chỉ route webhook nhận sự kiện máy tới máy. Quản trị máy qua SSM, Kubernetes API qua NLB nội bộ.

## Các điểm cần giữ khi hiện thực

- Mỗi tài nguyên có một chủ quản rõ ràng giữa Terraform, Ansible, Argo CD, Rollouts, HPA và Cluster Autoscaler.
- Năm app image được chọn từ CI candidate đáng tin cậy bằng digest. Migration chạy bằng artifact/Job riêng; runtime tắt Flyway startup và không dùng DB master/DDL credentials.
- Workload identity trên kubeadm cần triển khai riêng; không mặc định có sẵn tính năng identity của EKS.
- Migration images, metrics Gateway và OpenTelemetry đã triển khai. Khi đổi phiên bản, kiểm lại digest, scrape target và liên kết trace với log.
- Code trong `docs/examples/` và `docs/manual-aws/` là tài liệu thực hành. Lab Console dùng worker cố định và CIDR riêng; không trộn cấu hình của lab với lộ trình Terraform/ASG đầy đủ.

## Nguồn tài liệu

Các hướng dẫn AWS Console mô tả môi trường thực hành. Khi vận hành dev, đối chiếu [foundation](terraform/environments/dev/foundation), [cluster](terraform/environments/dev/cluster) và [Ansible](ansible) với kế hoạch Terraform trước khi áp dụng.
