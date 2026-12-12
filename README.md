# blog-infra

Repository hạ tầng AWS và bootstrap Kubernetes cho BlogApp, hướng tới môi trường dev dùng **kubeadm trên EC2**.

Cập nhật kế hoạch ngày **18/11/2026**. Terraform/Ansible và GitOps nền đã có kết quả từ các phiên trước, source CI đã publish image ứng dụng và migration. Điểm tiếp tục là cấu hình RDS thật, ba Flyway Job và lần phát hành BlogApp trên dev. Lộ trình đã tích hợp Checkov, webhook/auto-sync Argo CD, Alloy dùng chung cho log/trace, HPA/Cluster Autoscaler và backup/restore. Đọc [kế hoạch hoàn thiện dev](docs/ke-hoach-hoan-thien-dev.md) trước, rồi đối chiếu [tiến độ](docs/tien-do-dev.md) để phân biệt bằng chứng đã nhận với trạng thái cần kiểm tra lại.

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

## Quy trình triển khai dự kiến

1. **D0–D1:** chốt account/profile, domain, budget và versions; bootstrap S3/KMS remote state, versioning và locking. Bootstrap, foundation và cluster có state key riêng.
2. **D2–D3:** Terraform tạo VPC/subnets, IAM, buckets, RDS, ALB public, NLB API private, automation host, control plane và worker ASG khởi đầu bằng 0. Foundation và cluster là hai root/state riêng; foundation không phụ thuộc ngược cluster.
3. **D4–D6:** Ansible chạy từ automation host qua SSM, cấu hình OS/runtime, kubeadm init, Calico/CCM và workload identity. Hoàn thiện launch workflow trước khi tăng ASG lên hai worker; kiểm DNS, topology, storage và kubelet TLS/resource metrics theo các cổng bootstrap/GitOps.
4. **D7–D9:** bootstrap Argo CD/CMP; GitOps cài platform. Chuẩn bị DB/users và config/secrets trước, chạy migration Jobs rồi triển khai đủ năm workload bằng digest: frontend, gateway, auth, post và comment.
5. **D10–D12:** thêm Checkov cho infra/GitOps, webhook và auto-sync; triển khai metrics/logs/traces với Alloy nhận log/trace; thử blue-green/promote/abort/revert, HPA → Cluster Autoscaler → ASG tự join/drain, backup/restore và lưu evidence nghiệm thu.

Đường request dự kiến: Internet → ALB HTTPS → Traefik NodePort → frontend hoặc gateway `/api` → business services → RDS MySQL với ba database logic. Quản trị cluster đi qua SSM/automation host và NLB private.

## Các điểm cần giữ khi hiện thực

- Mỗi tài nguyên có một chủ quản rõ ràng giữa Terraform, Ansible, Argo CD, Rollouts, HPA và Cluster Autoscaler.
- Năm app image được chọn từ CI candidate đáng tin cậy bằng digest. Migration chạy bằng artifact/Job riêng; runtime tắt Flyway startup và không dùng DB master/DDL credentials.
- Workload identity trên kubeadm cần triển khai riêng; không mặc định có sẵn tính năng identity của EKS.
- Tài liệu ghi nhận các việc cần làm trong source: migration images, metrics gateway/quyền scrape và tracing instrumentation. Cần đối chiếu source hiện tại trước khi triển khai.
- Code trong `docs/examples/` và `docs/manual-aws/` là tài liệu thực hành. Lab Console dùng worker cố định và CIDR riêng; không trộn cấu hình của lab với lộ trình Terraform/ASG đầy đủ.

## Nguồn tài liệu

Nhập từ `/Users/hoangvinh/Documents/ChatGPT/Devops/blogapp-dev` và tài liệu Terraform bổ trợ ngày 02/11/2026. Các ghi nhận source, versions và kiểm thử trong tài liệu là lịch sử biên soạn; cần kiểm tra lại ở chặng implementation. Bản gốc tại thư mục Devops vẫn được giữ nguyên.
