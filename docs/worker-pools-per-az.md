# Chuyển worker dev sang hai ASG theo AZ

Cập nhật ngày 02/12/2026. PR #11 đã merge và người vận hành đã apply cấu hình hai ASG theo hai giai đoạn. Worker 1b tự bootstrap/join thành công; mục bằng chứng vận hành bên dưới ghi nhận kết quả thực tế. Các tài liệu snapshot cũ mô tả một ASG qua hai AZ là bằng chứng lịch sử.

## Mục tiêu

- `ap-southeast-1a`: giữ ASG và worker hiện có; bình thường min 1, max 2.
- `ap-southeast-1b`: thêm ASG riêng; bình thường min 1, max 2.
- Tổng công suất bình thường từ hai đến bốn worker. Cho phép min 0 theo từng AZ khi tạo từng giai đoạn hoặc tắt dev.
- Hai ASG đăng ký cùng target group ALB và dùng chung cluster Kubernetes.
- Terraform giữ `ignore_desired_capacity_changes = true`. Cluster Autoscaler điều chỉnh desired khi cụm hoạt động. Không áp lại cấu hình create-only để giảm chi phí thường ngày.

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

## Bằng chứng vận hành sau apply

- [PR #11](https://github.com/Vinh5905/blog-infra/pull/11) đã qua Terraform, Ansible syntax và Checkov, merge thành infra SHA `e6f1b5e3397bd9a2554ac5e88db015baf0db43ba`.
- Saved plan thực tế dùng SHA mới có 13 add, 15 change, 0 destroy, không thay đổi automation/control plane. Người vận hành đã apply và ASG 1b ban đầu min/desired 0.
- Kiểm tra xác nhận launch/termination hooks, EventBridge, lifecycle IAM và SSM default versions sẵn sàng; bootstrap Command document default version 4 dùng đúng SHA mới.
- Người vận hành tăng min/desired ASG 1b lên 1. SSM Automation `6f49b48e-fa98-44d3-bac9-2802e7b56dad` và bootstrap Command `2777f2fe-86e6-48c8-a95b-cda5fdac3621` thành công, không cần manual complete hook.
- ASG 1a: `blogapp-dev-workers-a12a4633e335c7b4578d7b00af`, worker `i-0ae815ea3c8b10224`, IP `10.10.10.154`. ASG 1b: `blogapp-dev-workers-1b-74989e8034e5e5038870908b26`, worker `i-004b4a51a3a53758e`, IP `10.10.11.172`. Cả hai min 1/max 2/desired 1, InService; các Node Ready, đúng topology zone và providerID.
- Đã đối chiếu serving CSR `csr-wbsh2` với EC2/node, requester/groups/server usages, chữ ký, subject và DNS/IP SAN. Người vận hành approve đúng CSR này; Approved/Issued. OpenSSL trên control plane xác minh CA và IP `10.10.11.172` thành công (TLS 1.3, Verification OK).
- Metrics Server trả dữ liệu cả hai worker. Calico, kube-proxy và EBS CSI node plugin trên 1b đều Ready. Hai ALB target instance:30080 healthy; hai Application app/config Synced/Healthy; cả năm Rollout Healthy với một Ready replica mỗi workload.
- Người vận hành đã gửi output Terraform cấu hình bình thường: cả hai AZ có min 1/max 2. Plan steady trước đó chỉ cập nhật output min của AZ 1b từ 0 thành 1, không thay đổi hạ tầng thực tế. Kết quả output cuối do người vận hành cung cấp, không phải một lần đọc AWS mới.

## Lịch sử chuyển đổi ASG ngày 02/12, không chạy lại trên cụm đã chuyển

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

## Nghiệm thu sau PR #15 và #16 ngày 12/12/2026

[workers.tf](../terraform/environments/dev/cluster/workers.tf) gắn `k8s.io/cluster-autoscaler/enabled=true` và `k8s.io/cluster-autoscaler/blogapp-dev=owned`. [Role IAM](../terraform/environments/dev/cluster/cluster-autoscaler-iam.tf) dùng OIDC cho `system:serviceaccount:kube-system:cluster-autoscaler`. Các quyền thay đổi SetDesiredCapacity và TerminateInstanceInAutoScalingGroup có điều kiện theo tag. Khi debug, kiểm tra cả discovery lẫn điều kiện IAM.

[Serving CSR](https://github.com/Vinh5905/blog-gitops/blob/main/docs/kubelet-serving-csr.md) đã tự duyệt khi thêm worker thật ở 1b. [Lần thử Autoscaler](https://github.com/Vinh5905/blog-gitops/blob/main/docs/cluster-autoscaler.md) tăng 1b từ 1 lên 2 rồi quay về 1, 1a giữ 1. CloudTrail ghi đúng role gọi thu hồi với giảm desired. Lần đầu controller tự chuyển pod, lần sau ghi ScaleDownEmpty. Xem [phân tích](https://github.com/Vinh5905/blog-gitops/blob/main/docs/troubleshooting/46-autoscaler-self-eviction.md).

Giới hạn 4 worker là tổng max cấu hình. Bài thử dừng ở 3. Chưa kiểm tra mất toàn AZ, refresh khi có tải hoặc khôi phục volume sang AZ khác. Control plane đơn vẫn là điểm lỗi chung.
