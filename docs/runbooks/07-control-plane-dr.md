# Nghiệm thu DR Level 2 · Thay control plane dev ngày 16/12/2026

**Kết quả đạt cho phục hồi tại chỗ và chuyển traffic trên dev.** Cụm kubeadm một control plane, cùng VPC và region Singapore. Máy cũ tắt trước khi máy mới chạy controller. Đã sử dụng lại RDS và các EBS dữ liệu hiện có. Các bài [PITR](05-rds-pitr-selective-recovery.md) và [restore PVC khác AZ](06-ebs-grafana-cross-az.md) có bằng chứng riêng.

## Chốt diễn tập ngày 16/12/2026

Đã tạo backup trực tuyến `20261216T034856Z` trên máy mới. Snapshot etcd hash `9c9babcb`, revision `1000104814`, 2.196 key. Đã thử restore bằng etcdutl vào thư mục tạm riêng và đối chiếu SHA-256 bản giải mã tải lại từ S3 với bản nguồn. Gói recovery đã qua kiểm tra checksum, giải mã và kiểm tra 21 file cùng địa chỉ API và peer. Chưa khởi động lại cả cụm từ bản mới này. Script laptop `dr-online-143.py` dùng ID máy mới.

Sau kiểm tra đã xóa EC2 cũ, root volume `vol-0bfd5319b68c2bdb5` và snapshot pre-DR. Root DR local không còn resource. Hai plan exit 0, target mới healthy, HTTPS 200. Không còn đường quay lui bằng EC2 cũ. Các bảng bên dưới mô tả thời điểm trước cleanup.

## Nguồn và đích

| Hạng mục | Mốc đã kiểm chứng |
|---|---|
| Bộ backup | `20261216T023413Z`, etcd 3.6.8, hash `39da9404`, revision `96886`, 1.387 key |
| Bảo hiểm trước diễn tập | Snapshot root 20 GiB `snap-0188f489f953d3248` đã completed. Snapshot này có trước mốc etcd |
| Máy cũ | `i-0df52f1ec9f333aa1`, `10.10.10.106`, stopped, Role `control-plane-rollback` |
| Máy thay thế | `i-0082f8a9805e43ded`, `10.10.10.143`, Kubernetes v1.36.6, Role `control-plane` |
| Điểm vào | `api.dev.blogapp.todicode.tech:6443` qua NLB `blogapp-dev-api`, target group `blogapp-dev-kube-api` |
| Workers | `10.10.10.216` và `10.10.11.181`, mỗi ASG min/desired/max 1/1/2 tại thời điểm nghiệm thu |

## Trình tự đã thực hiện

1. Tạo ConfigMap BEFORE, snapshot etcd, tạo AFTER rồi xóa BEFORE. Tắt control plane cũ, giữ hai ASG ở 0/0/0. Xác nhận đúng tài khoản, máy và target trước khi thao tác.
2. Chạy duy nhất playbook `10-os-runtime.yml` trên EC2 mới. Dừng kubelet, kiểm tra thư mục manifests trống. Dùng SSM, SSH xác minh host key, giải mã GPG trên laptop và truyền vào `tmpfs` quyền 0700. So SHA-256 hai đầu, kiểm tra hash nội bộ etcd và danh sách file recovery. Không đưa private key GPG lên EC2.
3. Giữ CA Kubernetes, etcd và front proxy, cặp khóa Service Account, cấu hình mã hóa, audit và kubeconfig quản trị. Cập nhật hostname, IP, probe và địa chỉ peer. Cấp lại leaf certificate apiserver, etcd server/peer và kubeconfig kubelet theo node mới bằng các phase riêng của kubeadm. Không chạy toàn bộ `kubeadm init`.
4. Dùng `etcdutl` từ image `registry.k8s.io/etcd:3.6.8-0` qua containerd. Restore vào thư mục mới, đặt `--name` theo FQDN máy mới, `--initial-cluster` và `--initial-advertise-peer-urls` cùng trỏ tới peer mới cổng 2380. Dùng `--bump-revision=1000000000` để vượt revision client từng thấy và `--mark-compacted` để watch cũ phải lấy lại danh sách. Không khôi phục thay đổi sau snapshot bằng cách tăng revision.
5. Chỉ đưa manifest etcd và API vào thư mục kubelet trước. Kiểm tra TLS trực tiếp tại IP mới, readyz, dữ liệu mốc và Secret. Đăng ký target mới, chờ healthy rồi bỏ target cũ. Khôi phục label và taint control plane, khởi động controller-manager và scheduler. Xóa đối tượng Node cũ sau khi xác nhận providerID, máy cũ stopped và không có VolumeAttachment phụ thuộc.
6. Bật RDS, automation host và hai ASG sau khi điều chỉnh tag inventory. Kiểm tra worker join, CNI, CSI, Argo CD, Rollouts và HTTPS. Dọn bản giải mã tạm, đóng tunnel. Không tự bật Cloudflare Tunnel.
7. Đưa EC2 và attachment đang phục vụ về state chính, giữ máy cũ trong root rollback riêng theo phần dưới.

## Bằng chứng và giới hạn

| Kiểm tra | Kết quả |
|---|---|
| Mốc phục hồi | BEFORE còn ở resourceVersion 96886, AFTER trả rỗng khi dùng `--ignore-not-found`. Revision danh sách node quan sát được là 1000098027. Yêu cầu Exact tại 97478 trả Expired |
| PKI và mã hóa | SAN khớp IP mới, etcd có leader, API readyz đạt, API đọc được 35 Secret, hard refresh `blogapp-dev-config` Synced/Healthy |
| Hạ tầng | 3/3 node Ready, 4 static Pod control plane Ready, hai automation execution Success, 59/59 Pod Ready, 5 PVC Bound và 5 attachment true |
| Nền tảng | Grafana database ok, Alloy 3/3, HPA Gateway đọc CPU 8%/60%. 15/16 Application Synced/Healthy. `platform-cloudflared-dev` đã OutOfSync/Missing ngay trong snapshot |
| Ứng dụng | 5 Rollout Healthy. Smoke HTTPS exit 0, hai tài khoản, tạo/đọc bài và bình luận, từ chối JWT sai, kiểm quyền sở hữu, dọn bài và bình luận |
| Sau đồng bộ | Hai plan đầy đủ exit 0, NLB chỉ còn máy mới healthy, trang chính HTTPS 200 |

Mốc backup 02:34:13 UTC, kiểm tra 59 Pod Ready lúc 03:33:25 UTC. Khoảng cách hai mốc gồm thời gian thực hành và chuẩn bị. Chưa có thời điểm bắt đầu mất dịch vụ chính xác để tính RTO. Chưa chứng minh RPO theo lịch tự động, HA, mất cả region, restore toàn bộ dữ liệu từ đầu hay rollback sau khi phát sinh ghi mới.

## Kiểm tra lại từ SSM trên máy đang active

Chạy từng khối trong cùng phiên. Kiểm tra context `kubernetes-admin@blogapp-dev` trước khi đọc cluster. Hai marker chỉ áp dụng cho lần diễn tập này.

```bash
k() { sudo /usr/bin/kubectl --kubeconfig=/etc/kubernetes/admin.conf --request-timeout=30s "$@"; }
```

```bash
k config current-context
```

```bash
k get --raw='/readyz?verbose'
```

```bash
k -n default get cm dr-before-20261216t023413z
```

```bash
k -n default get cm dr-after-20261216t023413z --ignore-not-found -o name
```

```bash
k get nodes -o wide
```

```bash
k get volumeattachments -o custom-columns='PV:.spec.source.persistentVolumeName,ATTACHED:.status.attached'
```

```bash
k -n argocd get applications.argoproj.io
```

```bash
k -n blogapp-dev get rollouts.argoproj.io,hpa
```

Smoke từ Git Bash ở repo ứng dụng. Lệnh tạo dữ liệu thử trên dev.

```bash
BLOG_URL=https://dev.blogapp.todicode.tech bash scripts/smoke-test.sh
```

## Đồng bộ Terraform sau cutover

Plan ban đầu muốn tạo lại attachment về máy cũ. Đã lưu bản sao hai state tại `backend-config/dr-20261216/` ngoài Git và kiểm tra version S3 có SSE-KMS. Dừng mọi apply đồng thời trong lúc đổi quyền quản lý. Các thao tác state riêng lẻ có khoảng trống giữa hai lần khóa. Không dùng lại plan trước cutover.

| Root | Địa chỉ | Đối tượng |
|---|---|---|
| `terraform/environments/dev/cluster`, S3 `dev/cluster.tfstate` | `module.control_plane.aws_instance.this[0]` | Máy mới |
| Cùng root | `aws_lb_target_group_attachment.control_plane` | ARN target group, ID máy mới, 6443 |
| `dr-control-plane/` ngoài repo, local backend | `aws_instance.rollback` | Chỉ máy cũ, prevent_destroy và kiểm tra trạng thái stopped |

Đã gỡ mapping `aws_instance.replacement` khỏi root DR rồi gỡ mapping EC2 và attachment cũ khỏi state chính. Import máy mới, attachment đang healthy và máy cũ vào đúng địa chỉ trên. Apply chỉ cập nhật tại chỗ, gồm tag EC2 và EBS. Đối chiếu lại bằng plan không target trên cả hai root. Không chạy lại chuỗi state rm/import như quy trình bật máy. Nếu import gián đoạn, dừng apply, đối chiếu AWS và từng mapping trước khi tiếp tục. Xem [xử lý state](03-terraform-state-recovery.md).

### Kiểm tra chỉ đọc trên laptop vận hành

Dùng Git Bash tại thư mục cha chứa `blog-infra`, `backend-config` và `dr-control-plane`. Phải đúng tài khoản 925271162060, region ap-southeast-1 và workspace default. Bản clone Git không chứa root rollback, tfvars hay state. Giữ bản bàn giao mã hóa ngoài Git.

```bash
aws sts get-caller-identity --profile default --query Account --output text
```

```bash
terraform -chdir=blog-infra/terraform/environments/dev/cluster output -raw control_plane_instance_id
```

```bash
AWS_PROFILE=default terraform -chdir=blog-infra/terraform/environments/dev/cluster plan -var-file="$PWD/backend-config/cluster.tfvars" -detailed-exitcode
```

```bash
terraform -chdir=dr-control-plane plan -detailed-exitcode
```

Mã 0 là sạch, 1 là lỗi, 2 là có khác biệt cần đọc. Kiểm tra lại sau mọi thay đổi ngoài Terraform.

### Giới hạn rollback và chi phí

Không bật đồng thời hai control plane có cùng CA. Nếu cần quay lui, dừng ghi, sao lưu trạng thái mới, cô lập máy đang phục vụ, đối chiếu các thay đổi từ sau snapshot và thống nhất điểm phục hồi trước khi đổi target. Đổi NLB đơn thuần có thể làm mất trạng thái mới. Sau cleanup, nếu cần phục hồi phải dựng máy thay thế từ bộ backup đã kiểm chứng. Không dùng plan cũ hoặc script còn ghim ID cũ.
