# Chuyển worker dev sang hai ASG theo AZ

Cập nhật ngày 02/12/2026. Tài liệu này ghi nhận code và plan đã review; **chưa apply AWS**. Các tài liệu snapshot cũ mô tả một ASG qua hai AZ vẫn là bằng chứng lịch sử, không phải cấu hình đích của thay đổi này.

## Mục tiêu

- `ap-southeast-1a`: giữ ASG và worker hiện có; bình thường min 1, max 2.
- `ap-southeast-1b`: thêm ASG riêng; bình thường min 1, max 2.
- Tổng công suất bình thường từ hai đến bốn worker. Cho phép min 0 theo từng AZ khi tạo từng giai đoạn hoặc tắt dev.
- Hai ASG đăng ký cùng target group ALB và dùng chung cluster Kubernetes.
- Giữ `ignore_desired_capacity_changes = true` để Terraform không ghi đè desired do vận hành hoặc Cluster Autoscaler quản lý sau này. Cluster Autoscaler chưa được cài trong thay đổi này.

## Các file và luồng

| File | Vai trò |
| --- | --- |
| `terraform/environments/dev/cluster/workers.tf` | Hai instance module theo AZ, mỗi nhóm chọn đúng private subnet và max 2 |
| `variables.tf` | Map min theo AZ, chỉ chấp nhận đúng hai AZ và số nguyên từ 0 đến 2 |
| `workers-moved.tf` | 11 moved block đưa tài nguyên cũ về key `ap-southeast-1a` |
| `worker-launch-events.tf` | Một EventBridge launch rule/target cho mỗi ASG |
| `worker-launch-automation.tf` | Hai runbook gắn đúng ASG/launch template, chung bootstrap Command document và execution role |
| `worker-launch-alerts.tf` | Hai rule nhận failure và hai alarm riêng; SNS thông báo dùng chung |
| `worker-launch-pause.tf` | Alarm của AZ nào gọi runbook suspend Launch của ASG AZ đó |
| `worker-termination-hook.tf` | Một termination hook cho mỗi ASG |
| `worker-termination-events.tf` | Rule chung nhận termination từ hai ASG và gửi SQS |
| `worker-termination-iam.tf` | NTH được heartbeat/complete lifecycle action trên cả hai ASG |
| `outputs.tf` | Xuất tên ASG, launch template và subnet theo AZ |
| `workers-create-only.tfvars.example` | Override lần đầu: min 1a=1, min 1b=0 |
| `ansible/playbooks/10-os-runtime.yml` | Đổi security mirror trước apt update; giữ nguyên suite và keyring Ubuntu |
| `ansible/inventories/dev/group_vars/aws_ec2.yml` | Mirror Ubuntu EC2 khu vực Singapore |
| `.gitattributes` | LF cho Terraform, template và shell script |

Launch: ASG của AZ → EventBridge của AZ → runbook của AZ → bootstrap trên automation host → Ansible join worker → hoàn tất launch hook.

Termination: một trong hai ASG → EventBridge chung → SQS → NTH → cordon/drain và heartbeat → hoàn tất termination hook. Hook hiện dùng default CONTINUE; không coi đó là bảo đảm drain luôn hoàn tất trước mọi tình huống timeout.

Alarm đếm MatchedEvents từ rule lỗi của từng runbook, threshold 3 trong kỳ 900 giây. Đây là số sự kiện, không phải số EC2 lỗi duy nhất. Khi alarm về OK, Launch không được tự resume.

## Bằng chứng review trước apply

- Người vận hành đã chạy `terraform init -backend=false -input=false -lockfile=readonly`, `terraform validate`, `git diff --check`: thành công.
- Review xác nhận đủ 11 moved block sang `ap-southeast-1a`; task đổi mirror nằm trước apt update; các file cluster Terraform/template/script không còn CRLF; fmt và diff check đều pass.
- Plan kiểm tra ngày 02/12 dùng đúng account `947856326077`, region `ap-southeast-1`, remote state `dev/cluster.tfstate` và override create-only: **13 add, 12 change, 0 destroy**.
- ASG cũ giữ nguyên ID/tên, đổi từ hai subnet sang subnet private 1a; min 0→1, max 19 thực tế→2, desired giữ 1.
- ASG mới chỉ dùng private subnet 1b, min/desired 0, max 2.
- Không có thay đổi automation host/control plane, không replace EC2 và chưa apply plan.
- Plan này còn dùng bootstrap SHA đang triển khai `590bc97fa051a2784853eec93eceebf5732286fd`; chưa dùng nó để bật worker mới vì SHA đó chưa chứa bản sửa Ansible mirror. Phải lập plan mới sau khi merge và chọn SHA mới.

## Thứ tự triển khai

1. Commit đúng code hai ASG, mirror và tài liệu này. Giữ phần monitoring hoặc các thay đổi dở không thuộc chặng này ngoài commit.
2. Mở PR và chờ Terraform validation gate, Ansible syntax gate, Checkov Terraform gate. Không ghi nhận CI đã pass khi chưa có run thực tế.
3. Sau merge, lấy full SHA trên main chứa bản Ansible sửa mirror và cập nhật input local `worker_bootstrap_commit`. Input này là SHA của repo `blog-infra`, không phải SHA app/GitOps.
4. Kiểm tra `aws sts get-caller-identity` trả đúng account. AWS_PROFILE dùng `blogapp-dev`; không nới `allowed_account_ids` để xử lý account mismatch.
5. Tạo plan mới cho **cluster root**, kèm file biến môi trường và `workers-create-only.tfvars.example`. Dừng nếu có destroy/replace, worker 1a không đúng AZ, hoặc thay đổi host ngoài phạm vi. Không apply foundation/monitoring trong bước này.
6. Sau khi review, apply đúng saved plan để tạo pipeline 1b ở capacity 0. Kiểm tra launch hook, EventBridge targets, IAM và runbook default version/bootstrap SHA đã sẵn sàng.
7. Tăng min và desired của ASG 1b lên 1. Theo dõi lifecycle Pending:Wait → bootstrap/join → Ready → InService. Không tự complete CONTINUE khi bootstrap chưa đạt.
8. Kiểm tra serving CSR đúng node/instance/SAN trước khi approve, sau đó kiểm tra metrics/logs/exec. Không approve hàng loạt CSR.
9. Bỏ override create-only và lập plan với cấu hình bình thường min 1 mỗi AZ; xác nhận không phát sinh destroy/replace hoặc reset desired ngoài ý muốn.
10. Đối chiếu cả hai worker Ready, ALB targets, Argo/workload health và smoke qua HTTPS dev. Workload không tự nhân đôi chỉ vì có hai worker; kiểm tra replicas/scheduling riêng.

## Storage và giới hạn HA

EBS gắn với AZ. Một worker pool tối thiểu ở mỗi AZ giúp có nơi chạy lại Pod dùng EBS khi ASG tạo node thay thế trong đúng AZ, nhưng không biến một EBS thành volume dùng xuyên AZ. Hỏng toàn AZ vẫn cần phương án phục hồi dữ liệu tương ứng.

Hai ASG không tự biến control plane đơn, Prometheus một replica hoặc RDS hiện tại thành HA hoàn chỉnh. Chặng này chuẩn bị worker capacity theo AZ; triển khai monitoring/observability, HPA/CA và backup/restore còn là các mốc tiếp theo.

## Trạng thái còn chờ

PR/CI thật, bootstrap SHA mới, plan/apply sau merge, worker 1b tự join, serving certificate, ALB và smoke hai worker. Không có thao tác scale, terminate hay apply AWS nào trong đợt chuẩn bị này.
