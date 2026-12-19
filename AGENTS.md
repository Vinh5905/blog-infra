# AGENTS.md — blog-infra

**Mốc đối chiếu 19/12/2026** · Source `1d2a953`, GitOps `ee24e97`, infra `de1460f`. Kiểm lại HEAD, môi trường và quyền trước thao tác. Giữ nguyên thay đổi chưa bàn giao. Dùng nhánh theo mục đích như `docs/...`, `feat/...`, `fix/...` hoặc `test/...`. Không đưa bí mật vào log, tài liệu hay ảnh demo.

[Chi phí](docs/cost-dev.md) · [RPO và RTO](docs/recovery-objectives.md) · [Mô hình đe dọa](docs/security-architecture.md) · [Giới hạn dev](docs/production-readiness.md) · [Demo 15 phút](docs/demo-dev.md)

Điểm bắt đầu cho teammate và coding agent tiếp quản hạ tầng dev BlogApp. Dùng lệnh từ repo root trừ khi hướng dẫn chỉ rõ automation host hoặc control plane.

## Trước khi thao tác

1. Đọc [tiến độ](docs/tien-do-dev.md), [kế hoạch chính thức](docs/ke-hoach-hoan-thien-dev.md), [lịch sử bật/tắt](docs/dev-power-state.md) và [checklist nghiệm thu](docs/04-nghiem-thu-va-van-hanh.md). Phân biệt bài lab AWS Console với môi trường Terraform đang quản lý.
2. Chạy `git status --short --branch`, `git diff --stat` và `git diff --cached --stat`. Kiểm tra thay đổi cục bộ, nhất là cluster root, trước khi tạo plan. Giữ nguyên phần việc của người khác. Khi checkout sạch, tạo nhánh theo mục đích từ origin/main sau khi fetch.
3. Dùng danh tính được cấp riêng. Kiểm tra đúng tài khoản dev, region ap-southeast-1 và backend trước thao tác AWS. Không lấy ID instance trong nhật ký cũ làm mục tiêu. Worker có thể đã được thay thế. Nếu thiếu quyền, ghi rõ phần chưa kiểm được.

## Ai quản lý phần nào?

| Khu vực | Mã nguồn và ranh giới |
|---|---|
| State | [bootstrap/state](bootstrap/state) tạo nền lưu state. Phân biệt state của bootstrap, foundation và cluster. Không đổi backend hoặc di chuyển state chỉ để chạy validate. |
| AWS | [foundation](terraform/environments/dev/foundation) và [cluster](terraform/environments/dev/cluster). Kiểm outputs và phụ thuộc trước khi plan. Khi sửa worker, xem [hai ASG theo AZ](docs/worker-pools-per-az.md), launch/termination hook, SSM và OIDC. |
| Kubernetes | [Playbook](ansible/playbooks) qua [automation host](docs/runbooks/01-automation-host.md). Xem [OIDC](docs/runbooks/02-oidc-public-documents.md). Playbook 50 và [values](ansible/files/argocd-values.yml) bootstrap Argo CD. Không chạy lại toàn bộ bootstrap để xử lý lỗi một pod. |
| Workload | [blog-gitops](https://github.com/Vinh5905/blog-gitops) quản lý platform Applications, Helm, dashboard và release. [blog_app_microservices](https://github.com/Vinh5905/blog_app_microservices) quản lý code, schema migration, build và image. |

## Mốc bàn giao 12/12/2026

Infra #16 `a4fdff3`, GitOps #51 `bbad434`, source #21 `e947c8b`. Dev là kubeadm tự quản trên EC2. Sau lần thử 2 → 3 → 2 worker, một control plane và hai worker Ready. HTTPS smoke đạt. Xác minh lại trạng thái và chi phí trước khi vận hành.

- Khi dev hoạt động, hai ASG ở 1a/1b có min 1, max 2 mỗi nhóm. Terraform quản lý giới hạn, tags và IAM. Cluster Autoscaler quản lý desired sau bootstrap. Giữ ignore_desired_capacity_changes. Không lấy mục tiêu hai worker làm lý do terminate thủ công.
- Khi điều tra scale, kiểm Pod Pending do thiếu tài nguyên, requests, topology, PDB, log controller, ASG activity và CloudTrail. Pod Autoscaler từng phải chuyển node làm bộ đếm unneeded bắt đầu lại. EBS có ràng buộc AZ.
- HPA Gateway đã thử dưới tải riêng. Chưa chứng minh cả chuỗi HPA → Pending → ASG trong một lượt. Một control plane và hai AZ chưa đủ để tuyên bố HA.

## Kiểm tra thay đổi trước PR

Bash trên checkout sạch, Terraform theo [workflow](.github/workflows/terraform-validate.yml). Init dưới đây có thể tải module/provider và ghi .terraform cục bộ. Không dùng thư mục đang thao tác backend production.

~~~bash
(
  set -eu
  terraform fmt -check -diff -recursive terraform
  terraform fmt -check -diff -recursive bootstrap/state
  for root in bootstrap/state terraform/environments/dev/foundation terraform/environments/dev/cluster; do
    terraform -chdir="$root" init -backend=false -input=false -lockfile=readonly -no-color
    terraform -chdir="$root" validate -no-color
  done
  git diff --check
)
~~~

Với thay đổi Ansible dùng inventory thử theo [Ansible CI](.github/workflows/ansible.yml). Rà [Checkov](.github/workflows/checkov.yml) và [baseline](docs/checkov-baseline-dev.md) nếu chạm IaC. Validate thành công chưa chứng minh plan an toàn.

## Kiểm tra AWS chỉ đọc

Dùng tên profile dev của người tiếp quản nếu khác. Không đưa ARN, token hoặc thông tin nhạy cảm từ output vào PR công khai.

~~~bash
(
  set -eu
  export AWS_PROFILE=blogapp-dev AWS_DEFAULT_REGION=ap-southeast-1 AWS_PAGER=""
  aws sts get-caller-identity
  aws autoscaling describe-auto-scaling-groups --query 'AutoScalingGroups[?starts_with(AutoScalingGroupName, `blogapp-dev-workers`)].[AutoScalingGroupName,MinSize,DesiredCapacity,MaxSize]' --output table
  aws rds describe-db-instances --query 'DBInstances[?starts_with(DBInstanceIdentifier, `blogapp-dev`)].[DBInstanceIdentifier,DBInstanceStatus,BackupRetentionPeriod,LatestRestorableTime]' --output table
)
~~~

Với thay đổi live được giao, dùng đúng root, backend, biến và plan đã review. Dừng khi scope, tài khoản, replacement, destroy hoặc chi phí lệch dự kiến. Không đưa state, saved plan, tfvars thật, credentials, kubeconfig, khóa age hay snapshot vào Git. Không tự bật/tắt dev hoặc chạy apply, destroy, restore chỉ để kiểm tra tài liệu. Khi dùng SSM, xác nhận đúng node và vai trò trước khi thao tác.

## Thứ tự bàn giao

1. Đọc [runbook](docs/runbooks/README.md) cho các bài RDS PITR, EBS, control plane và backup đã ghi nhận. Kiểm mốc đo còn thiếu trước khi báo RTO hay RPO.
2. Đối chiếu [Cloudflare](docs/cloudflare-security-dev.md). Web dùng `blogapp-dev.todicode.tech`. Dashboard dùng Access và Tunnel. Giữ webhook đúng `/api/webhook`, xác thực HMAC, tránh khôi phục Ingress cũ.
3. Theo [Final Acceptance](docs/final-acceptance-dev.md). Cập nhật tiến độ, kỳ chi phí, bằng chứng và giới hạn. Bài demo dùng bằng chứng DR đã lưu. Giữ lại dữ liệu lịch sử khi bổ sung lần chạy mới.
