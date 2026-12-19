# Trạng thái bật/tắt dev

## 19/12/2026 · Tắt rồi bật lại dev

Đã lưu capacity, cordon và drain ba worker, giữ EBS CSI cho đến khi năm volume available và không còn VolumeAttachment. Hai ASG về min/desired 0, ba worker terminated, RDS và hai máy control plane, automation stopped. PVC được giữ. Chi phí lưu trữ và một số dịch vụ mạng vẫn tiếp tục.

Khi bật lại, khôi phục desired 2 ở 1a và 1 ở 1b theo snapshot trước khi tắt. Ba workflow bootstrap thành công. Alloy từng Pending vì thiếu memory requests trên 1b. Sau khi kiểm replica và PDB, đã dùng eviction cho từng replica trùng node của EBS CSI, Traefik và Argo Rollouts. Kết quả 67/67 Pod Ready, 5 volume attached. Tại [mốc 11.1](final-acceptance-dev.md) còn hai worker và 60 Pod Ready. Không áp cố định số Pod này cho lần sau.

Trước lần tắt tiếp theo, kiểm tra [bảo trì và cảnh báo backup](runbooks/08-backup-monitoring.md), Job, thao tác Argo CD và ánh xạ PVC/PV. Đọc lại trạng thái RDS thực tế thay vì dùng thời điểm tự bật của lần dừng cũ.

## Nhật ký cũ

**16/12/2026 · Sau [DR](runbooks/07-control-plane-dr.md)** dùng output `control_plane_instance_id` của cluster. Đã xóa máy rollback, EBS và snapshot pre-DR sau khi kiểm chứng backup `20261216T034856Z`. Không bật theo danh sách ID lịch sử.

**Mốc kiểm tra cuối ngày 12/12/2026 sau GitOps #51.** Tại lần kiểm tra, dev đang chạy. [Scale-in tự động](worker-pools-per-az.md) thu hồi worker thử ở 1b, còn hai worker Ready và một control plane. ASG mỗi bên desired 1. Đây là lần khác với thao tác thủ công ghi bên dưới. Không suy ra trạng thái nguồn hoặc chi phí hiện tại từ nhật ký. Tra lại AWS trước khi bật/tắt.

Cập nhật 12/12/2026, account 947856326077, region ap-southeast-1, profile blogapp-dev.

## Mốc sau khi giảm thủ công từ ba xuống hai worker, trước bài thử HPA

Người vận hành đã promote đủ năm Rollout, xác nhận blue cũ scale0 và full HTTPS smoke PASS. Release011df05 Healthy với gateway6dd7fd44d, frontend7557d5d787, Comment5b4976bd5f, Post779b785f69, UserAuth5995b996c7. Trước scale-in, SSM988318a9-6529-46da-a621-2871f64c2c8c xác nhận còn đúng năm app Pod và cả bốn node Ready.

Đã cordon/drain node ip-10-10-11-188.ap-southeast-1.compute.internal (EC2i-06fa9d03ab97958dd) bằng eviction, --ignore-daemonsets và --delete-emptydir-data; không --force/--disable-eviction. SSM6d8671b8-82ee-495e-a20c-57e3d0ac2654 Success. Gateway/Comment và các controller đã khởi động lại trên hai worker được giữ. Tempo ban đầu chờ exclusive attachment detach, sau đó chuyển đúng EBSvol-0aa6b28260781e28f sang i-02c6d0922d4235bfb cùngAZ1b. Không force detach/xóa PVC.

SSM ecc451e0-ad4e-49f4-8997-383f5de954e6 Success: mọi workload ngoài DaemonSet trên node drained đều Ready, năm PVC Bound, không còn VolumeAttachment trên node188; node còn lại không MemoryPressure/DiskPressure. Tempo/Loki/Grafana/Prometheus/Alertmanager và publicHTTPS trả200; Grafana databaseok; trace fc5b4d4e3c5b7ef5e90b4dd28ae97426 trước khi chuyển vẫn đọc được sau restart. RAM snapshot node1a70%, node1b20261%.

Đã gọi terminate-instance-in-auto-scaling-group --instance-id i-06fa9d03ab97958dd --should-decrement-desired-capacity sau khi kiểm đúng account/group/instance và AWS xác nhận chỉ root disk còn gắn target. ASG1b desired2→1, min1/max2 giữ nguyên; ASG1a min1/desired1/max2 giữ nguyên. Activity6ca6899a-ec0c-0ca4-de77-2e4a0c1a0a88 sau đó Successful/progress100. Đã đợi đủ ALB deregistration delay300s và lifecycle thay vì bypass. AWS xác nhận EC2i-06fa9d03ab97958dd terminated; root EBSvol-0b49c4ded335f9ae3 đã bị xóa (InvalidVolume.NotFound). Các EBS dữ liệu không bị xóa.

Full HTTPS smoke sau drain SSM3334eb45-1b74-48f4-b041-3d7fa6428a23 Success: frontend, hai signup/login, CRUD post/comment, malformed JWT, ownership và cleanup. Dùng script pinned e947c8b, đối chiếu SHA256f57c3ea981bb14bb04d065ccc742eafbcdb2f621a37bdb0f5ee9048c66e55f16 với tracked source trước khi chạy. Hai synthetic smoke accounts còn lại, post/comment đã cleanup; file script tạm đã dọn.

Trạng thái cuối đã xác minh: worker1a i-07d5ebe37110af3d9/IP10.10.10.229 và worker1b i-02c6d0922d4235bfb/IP10.10.11.202, mỗi ASG min1/desired1/max2 và đúng một instance InService/Healthy. SSMdd1aedf0-9db0-40b7-8f1d-163471417b27 Success: sau khi AWS terminated, dọn Node cũ đã cordon/drain/không VolumeAttachment nếu còn, chờ orphan Pods hết; Kubernetes còn đúng hai worker và control plane, cả ba Ready/không cordon/không MemoryPressure hoặc DiskPressure. Mọi workload Ready, năm Rollout Healthy/một replica, Application Synced/Healthy; năm PVC Bound và attachment attached=true trên đúng hai worker; bốn app Prometheus job up=1; publicHTTPS200. CPU/RAM cuối worker1a khoảng6%/70%, worker1b7%/65%, control plane11%/69%, là một mẫu tải nhẹ. Control plane/automation/RDS vẫn giữ hoạt động. Không apply Terraform working tree hoặc thay Secret/image digest trong đợt vận hành.

## Preflight giảm về hai worker — 12/12/2026

Người vận hành yêu cầu đánh giá giảm một worker để tiết kiệm chi phí. Đã kiểm tra đúng account947856326077/ap-southeast-1: ASG1a min1/desired1/max2, ASG1b min1/desired2/max2, không suspended process hoặc scaling policy. Ba worker c7i-flex.large đều InService/Healthy; control plane và ba worker Kubernetes Ready/không cordon. Chưa thay đổi capacity, cordon, drain hoặc terminate trong đợt preflight này.

SSM fe137c42-b8e9-4497-8f0d-aa5a05c05355 và fcaa0b1e-a006-416d-aee3-94ce28f90696 Success xác nhận GitOps release mới đã sync revision011df05f85fc57ab565a2b102ba57c09ff22f63e. Ba migration Complete; cả năm Rollout Paused/BlueGreenPause, đủ10 Pod ứng dụng Running/Ready. Preview gateway6dd7fd44d, frontend7557d5d787, Comment5b4976bd5f, Post779b785f69, UserAuth5995b996c7. Application Synced/Suspended là trạng thái chờ promote; chưa nghiệm thu smoke/correlation hoặc promote release này.

RAM snapshot: worker1a2711Mi/73%, worker1b1882346Mi/63%, worker1b2022258Mi/60%; đây là mẫu tức thời, không phải benchmark. Effective pod requests hiện tổng6432Mi trên ba worker (đã tính init container/overhead), trong khi hai worker tổng allocatable khoảng7424Mi; số requests chưa tính đủ host overhead/actual usage nên không dùng phép cộng này để khẳng định scale-in an toàn. Các container blue cũ dùng khoảng1419Mi theo top pods. Nên kiểm thử green, promote có kiểm soát và chờ blue scale0 trước khi thử giảm; không dùng tiết kiệm chi phí làm lý do tự promote hoặc abort release chưa nghiệm thu.

Giữ worker1a cho PVC Grafana/Prometheus/Alertmanager. Loki hiện trên1b202, Tempo trên1b188, năm PVC đều Bound và năm attachment attached=true. Thu hồi một worker1b sẽ cần chuyển ít nhất một StatefulSet/PVC trong cùngAZ; ưu tiên graceful drain, theo PDB và chờ detach/reattach, không xóa PVC hoặc force detach. Hai PDB hiện cho phép một eviction (Typha và EBS CSI controller). Sau khi blue đã thu hồi, kiểm lại capacity/requests, lựa chọn một instance1b và giữ node cordoned trong lúc xác nhận Pod chuyển đủ Ready. Khi thành công mới giảm ASG1b desired2→1 bằng terminate-instance-in-auto-scaling-group --should-decrement-desired-capacity cho đúng instance đã drain, giữ min1/max2. Nếu pending/thiếu RAM thì uncordon và giữ ba worker; chưa terminate.

Terraform module đang ignore_desired_capacity_changes=true nên đây là thay đổi runtime desired, không cần apply working tree Terraform đang sửa dở. Mục tiêu cuối là hai worker, một mỗiAZ; max2 mỗi ASG vẫn chỉ là trần, không phải bằng chứng đã có Cluster Autoscaler. Khi blue-green lần sau cần kiểm lại dung lượng và có thể tăng tạm worker. Nguyên nhân gốc heartbeat cũ vẫn chưa được xác định; CI publication recovery không chứng minh mọi sự cố hạ tầng đã được khắc phục.

Tài liệu: https://kubernetes.io/docs/tasks/administer-cluster/safely-drain-node/ ; https://docs.aws.amazon.com/cli/latest/reference/autoscaling/terminate-instance-in-auto-scaling-group.html

## Lịch sử trước scale-in — ba worker sau reboot và nghiệm thu pool

Xác nhận mới từ người vận hành ngày 12/12: worker 1a đã uncordon; cả bốn node Ready. Grafana rollout thành công, Prometheus/Alertmanager Ready, Alloy DaemonSet rollout thành công; tất cả Pod monitoring đủ container Ready và năm PVC Bound. Ba worker vẫn gồm một ở 1a và hai ở 1b.

PR GitOps #30 đã merge tại 8145fa91c83315a9348568e5a074ee5a78512a40. Argo CD sync đúng revision, ba migration Complete, năm Rollout có scale-down delay 180 giây; env và metrics Hikari trên ba backend mới đều 5/1. Người vận hành chạy smoke backend preview, gateway preview và HTTPS sau promote đều PASS; cả năm Rollout Healthy/Ready1, Application blogapp-dev Synced/Healthy. Bốn blue cũ backend/gateway đã scale về 0 và gateway blue Pod đã kết thúc. Chưa thay đổi desired worker về baseline hai worker hoặc sửa IAM/Secret trong quy trình này.

SSM e174ddfc-ec8e-4bc3-9876-a0f6aee1f133 xác nhận bốn node Ready/không cordon, bốn blue ReplicaSet desired/current=0 và Application Synced/Healthy đúng revision. CPU control plane/1a/hai 1b khoảng 9%/4%/5%/6%, RAM 67%/62%/45%/49% ở một lần đo. CloudWatch DatabaseConnections phút 01:36–01:37 ngày 12/12 là 3 (Average/Maximum). Chưa coi đây là benchmark/SLO hoặc kết luận nguyên nhân heartbeat trước đó. Bước observability còn lại: phát hành code request logger từ source; Backend CI signing vẫn bị Rekor HTTP 500, run Trivy rescan xanh không phải release mới.

Mốc 01:05 ngày 12/12/2026: control plane và ba worker Ready; worker 1a 10.10.10.229 vẫn SchedulingDisabled theo chủ đích. Người vận hành đã abort ba backend preview và reboot đúng EC2 i-07d5ebe37110af3d9 sau khi node mất heartbeat. Ba active backend, gateway và frontend đã Ready trên các worker 1b; ba preview backend ReplicaSet về 0/0/0. Gateway preview vẫn chờ promote. BlogApp có thể Synced/Degraded vì abort, không promote trong giai đoạn phục hồi.

SSM c40e1178-dbcb-45a2-a9eb-0805dde0def3: host 1a uptime một phút, available RAM khoảng 3.0Gi, memory PSI=0, các mẫu vmstat sau dòng đầu không có blocked task/I/O wait, kubelet và containerd active. Chưa xác định nguyên nhân gốc của heartbeat; không có bằng chứng để kết luận OOM. CloudWatch DatabaseConnections phút 01:02/01:03 là 30, phút 01:04 là 31 (Average/Maximum); đây chưa phải nghiệm thu pool 5/1.

SSM 73c08167-f6d7-47ce-a6eb-5d54b602e9a6: năm PVC vẫn Bound; Argo CD và controller Rollouts đã hoạt động trên 1b. Grafana/Alertmanager còn Pending, Prometheus/Alloy trên 1a còn khởi động lại; chưa nghiệm thu monitoring sau sự cố. Bước được hướng dẫn tiếp là uncordon 1a và chờ monitoring/volume hồi phục. PR GitOps #30 cho pool 5/1 và scale-down 180 giây đã PASS CI, chưa merge/deploy tại mốc ghi nhận này.

### Ảnh chụp đầu lần bật, trước sự cố worker 1a

Kiểm tra cuối rạng sáng 12/12/2026 (SSM a320c374-40e5-4bd6-8d49-4a33856c5c6d Success): control plane và ba worker Ready; web GET HTTP 200. Grafana /api/health HTTP 200/database=ok; Prometheus /-/ready, Loki /ready và Tempo /ready đều HTTP 200. Prometheus có ít nhất một target up=1 cho mỗi job gateway, UserAuth, Post và Comment. Năm PVC monitoring vẫn Bound, giữ dữ liệu cũ. Đây là kiểm tra readiness/GET, không phải smoke test CRUD đầy đủ.

Capacity đang chạy: control plane i-0d771914a601b65ce, automation i-0927cd65cc13302d8; worker 1a i-07d5ebe37110af3d9; worker 1b i-02c6d0922d4235bfb và i-06fa9d03ab97958dd. ASG 1a min=1/desired=1/max=2, ASG 1b min=1/desired=2/max=2, không có suspended process. RDS blogapp-dev available. Desired=2 của pool 1b là điều chỉnh vận hành tạm để có dung lượng khởi động blue-green, chưa thay đổi Terraform min/max hoặc apply working tree đang sửa dở. Khi giảm về baseline hai worker, cần đánh giá placement/requests và dung lượng blue-green trước khi scale in.

Argo CD và monitoring Pods Ready, Alloy 4/4 (một Pod trên mỗi node, gồm control plane). Các Application nền tảng đã trở lại Synced; không kết luận tất cả Healthy ở mọi thời điểm vì rollout controller vừa khởi động lại. BlogApp Synced/Suspended vì bốn backend chờ promote; tất cả bản active Ready ở SSM 2fa74d34-60f9-474b-8a69-ed3ad43ef1f4, riêng UserAuth preview CrashLoopBackOff còn cần xử lý. Không promote release trong thao tác bật máy.

Lỗi API phát hiện thêm: MySQL `Too many connections` kéo theo Hibernate không lấy được JDBC metadata rồi báo không xác định được dialect. Đã xác minh trực tiếp bằng truy vấn đọc qua SSM port forwarding + TLS xác thực hostname: `@@max_connections=60`, `@@wait_timeout=28800`; tại 17:04:31 UTC ngày 11/12 (00:04:31 ngày 12/12 giờ Việt Nam), Post và Comment mỗi service giữ khoảng 20 session, UserAuth khoảng 10 session. Đây là các pool của workload hiện tại; không thấy session từ worker 10.10.11.202 đã reboot để có căn cứ dọn kết nối treo. Không KILL session, không tăng max_connections hoặc đổi mật khẩu. Không sửa dialect để che lỗi kết nối. Cần giới hạn Hikari pool theo ngân sách kết nối của cả blue + green và phần dự phòng quản trị trước khi promote preview. Tunnel chẩn đoán đã đóng; credentials chỉ giữ trong bộ nhớ tiến trình, không đưa vào repo hoặc SSM command/log.

### Diễn biến khôi phục và bằng chứng

Yêu cầu bật dev bắt đầu lúc 23:38 ngày 11/12/2026 (giờ Việt Nam). Control plane i-0d771914a601b65ce và automation i-0927cd65cc13302d8 đã running/checks OK/SSM Online; RDS blogapp-dev đã available. Snapshot trước thao tác: TEMP/blogapp-dev-resume-before-20261211T233858.json.

Khôi phục mỗi pool min=1/desired=1/max=2. Bootstrap worker 1a đầu tiên i-09c943b5efa678653 thất bại do Ubuntu regional mirror HTTP 503 khi tải containerd/runc; ASG tự thu hồi và tạo i-07d5ebe37110af3d9 thành công (Automation b4314bfd-41f6-4144-82ff-72919c82c46e). Worker 1b i-02c6d0922d4235bfb bootstrap thành công (cfe93b48-0973-4280-8e73-690525f028ca). Không đổi package pin hoặc bootstrap source để xử lý lỗi mirror này.

SSM 5eeebc2a-0e05-4e07-a66f-d1de27b0aa97 ghi nhận ba node Ready, bốn CSR mới Approved,Issued tự động, năm PVC Bound và năm VolumeAttachment attached=true đúng AZ. Node mới: 1a ip-10-10-10-229.ap-southeast-1.compute.internal; 1b ip-10-10-11-202.ap-southeast-1.compute.internal. Trạng thái này là ảnh chụp ban đầu, chưa đủ kết luận môi trường ổn định.

Sau đó worker 1b mất heartbeat (NodeStatusUnknown); requests RAM trên node đạt 3696Mi/99% allocatable, một Alloy Pod Pending vì Insufficient memory. Không có bằng chứng OOM để kết luận nguyên nhân heartbeat. Web trả HTTP 502 ở SSM 4a8b1991-4e8f-4132-9402-9353e96e49bc. Tăng tạm desired pool 1b từ 1 lên 2, giữ min=1/max=2, nhằm bổ sung chỗ chạy workload; worker bổ sung i-0770924e182c16924 đang bootstrap. Tổng mục tiêu tạm thời là ba worker, không phải baseline hai worker. Chưa nghiệm thu hoàn tất lần bật này.

Đã hard refresh Application để bỏ kết quả ComparisonError cũ khi repo-server chưa sẵn sàng (SSM 7725bf57-47fe-432e-9441-de39a11aacac); không manual sync/promote. Backend blue-green vẫn Paused theo cấu hình release hiện có. Không reset Secret, sửa image digest hoặc force detach/delete PVC.

Worker 1b mất heartbeat kéo dài và lệnh chẩn đoán SSM không phản hồi. Đã cordon node ip-10-10-11-202 (SSM 35431fe2-1947-4c2a-b6a9-c43a59a8a495 Success) rồi gọi EC2 reboot riêng i-02c6d0922d4235bfb. Không force delete Pod/Node hoặc detach EBS. Worker bổ sung i-0770924e182c16924 cũng lỗi Ubuntu mirror HTTP 503 trước bước join; ASG đang thay bằng i-06fa9d03ab97958dd (Automation 39502f9e-aaec-4750-ad62-e8abd59f3170). Theo dõi đến khi phục hồi, không đánh dấu môi trường Healthy dựa trên trạng thái Pod lưu cũ của node NotReady.

SSM 029347e1-6925-47e2-aacf-c92084cb4f6d xác nhận node 1b cũ trở lại Ready. SSM 2f889dc5-986e-40cd-b0f1-85fdd0900be5 Success đã uncordon node này và ghi nhận cả bốn node Ready (một control plane, ba worker). Worker bổ sung thành công i-06fa9d03ab97958dd tương ứng node ip-10-10-11-188.ap-southeast-1.compute.internal; cả hai worker 1b InService. Các Pod bị eviction khi node mất heartbeat đang được controller tạo lại, cần chờ stateful workloads và HTTP hồi phục trước khi nghiệm thu.

## Lịch sử bật lại dev sáng 11/12/2026

- Control plane i-0d771914a601b65ce và automation i-0927cd65cc13302d8 running, EC2 system/instance checks OK, SSM Online. RDS blogapp-dev đã available trước yêu cầu bật máy, không cần start lại.
- Hai ASG min=1/desired=1/max=2, mỗi AZ một worker InService; không còn process bị suspend. AZ 1a: i-02d4ab1914721789a, node ip-10-10-10-31.ap-southeast-1.compute.internal. AZ 1b: i-020a624f0e1bb1d5b, node ip-10-10-11-6.ap-southeast-1.compute.internal.
- Cả ba node Ready; bốn CSR client/serving mới tự Approved,Issued. Năm Rollout BlogApp Healthy/Ready1; toàn bộ 14 Application Synced/Healthy tại lần kiểm tra cuối.
- Argo CD và monitoring Pod đều Ready. Năm PVC vẫn Bound, năm VolumeAttachment attached=true; Grafana/Prometheus/Alertmanager ở AZ1a, Loki/Tempo ở AZ1b, giữ nguyên volume đã ghi ở lần tắt trước.
- Prometheus trả up=1 cho gateway và ba backend. Loki /ready, Tempo /ready và Grafana /api/health đều HTTP 200; Grafana database=ok. GET trang chủ web dev HTTP 200 (không thay thế bài test đầy đủ nghiệp vụ).

Bootstrap AZ1b đầu tiên thất bại vì Ubuntu mirror trả HTTP 503 khi tải containerd/runc. Automation 0c354ddc-fb32-40e1-a95a-10f0be000a53 failed và loại worker i-03a66dd351abb562c; ASG tạo máy thay thế. Tạm suspend Launch trong lúc đối chiếu mirror rồi đã resume cả hai ASG. Không đổi phiên bản pin, không sửa bootstrap source. Bootstrap AZ1a 9807f447-06f3-4c86-be5a-ce385f1a00cf và AZ1b thay thế 5be1bfa0-a0fc-4198-a534-9808b7679d56 đều Success. Lỗi tải không chứng minh package đã bị gỡ: hai worker sau đó cài đúng cấu hình hiện có thành công.

SSM 62daa87d-f67e-4487-8543-093f4ad930ae Success chờ CSI/Argo CD/monitoring/ứng dụng Ready và xác nhận năm PVC attach. Hard refresh các Application còn lỗi so sánh cũ lúc repo-server chưa chạy (5842f019-5a22-4092-9025-7cf54ecf20dd), không manual sync/promote. Kiểm tra cuối 739b8d37-4448-4405-92a1-050c395a932f Success xác nhận GitOps, metrics và HTTP readiness. Snapshot capacity trước resume: TEMP/blogapp-dev-resume-before-20261211.json.

Tài nguyên chưa phân bố đều sau khởi động: top nodes ghi nhận worker1a khoảng 82% RAM, worker1b khoảng 27%; đây là số đo tại thời điểm startup, chưa kết luận nguyên nhân sự cố heartbeat cũ. Cần xử lý requests/limits và placement trước nghiệm thu tải. Không đổi source, credential hoặc image digest trong thao tác bật máy này.

## Lịch sử tắt dev lúc 03:20 ngày 04/12/2026

Xác minh AWS API lúc 03:20:48 giờ Việt Nam: completed=true.

- Control plane i-0d771914a601b65ce và automation i-0927cd65cc13302d8: stopped.
- Hai ASG worker min=0/desired=0/max=2, Instances rỗng. Worker i-00dadc81290d5b080 (1a) và i-085c9f434956a9431 (1b) terminated. Không còn EC2 mang tag Project=blogapp/Environment=dev đang hoạt động tại ap-southeast-1.
- RDS blogapp-dev: stopped. AutomaticRestartTime=2026-12-10T20:18:28.632000+00:00, tương ứng 03:18:28 ngày 11/12/2026 giờ Việt Nam.
- Năm PVC monitoring vẫn Bound trước khi tắt. Cả năm EBS available, Attachments rỗng: Alertmanager vol-066c54b5221a7446f; Grafana vol-06b0d259cb91ce22a; Prometheus vol-0486009599cf677c8; Loki vol-04c8ecfc4d25aa70d; Tempo vol-0aa6b28260781e28f. Mapping dựa trên PV/CSI thực tế ở lần kiểm tra này.
- Giữ dữ liệu, Grafana/Slack Secret và age key. NAT Gateway, ALB/NLB, EBS và storage/backup RDS vẫn phát sinh phí.

Preflight SSM ce3088de-d896-4843-a884-eb2689995f8e Success: không có Application operation hoặc Job active; phát hiện đủ năm volume. Cordon đúng providerID hai worker (cab5dc17-b9be-43b6-8490-7dea9014a325), lưu capacity trước khi đưa hai ASG về 0. Drain hai worker với selector giữ EBS CSI controller (baa42a56-dfba-4d57-b557-9fb6b2cd307f, Success). Sau khi AWS xác nhận cả năm EBS available, kiểm tra VolumeAttachment rỗng và graceful delete CSI controller Pod để lifecycle drain kết thúc (dc22859a-429a-4d6b-9174-8f387ceb5a5e, Success). Không force detach/delete hoặc sửa PDB. Chờ connection draining/ASG rỗng rồi dừng control plane cuối cùng.

Snapshot cục bộ: TEMP/blogapp-dev-shutdown-tempo-before-20261204.json và TEMP/blogapp-dev-shutdown-tempo-final-20261204.json. Khi bật lại, start RDS/hai EC2 cố định, chờ control plane/automation sẵn sàng rồi khôi phục hai ASG min=1/desired=1/max=2. Worker mới cần tự join/approve CSR và attach lại năm PVC đúng AZ; không áp dụng saved Terraform plan cũ. Sự cố worker/repo-server trước đó chưa kết luận nguyên nhân gốc; cần theo dõi sau resume.

## Yêu cầu và phạm vi

Người vận hành đã yêu cầu bật lại dev để tiếp tục nghiệm thu Slack. Đã xác minh account 947856326077/tag dev, start hai EC2 cố định/RDS và khôi phục hai ASG min=1/desired=1/max=2. Giữ nguyên cấu hình, dữ liệu, Secret Grafana/Slack và age key.

## Lịch sử bật lại dev lúc 22:22 ngày 03/12/2026

- Control plane i-0d771914a601b65ce và automation i-0927cd65cc13302d8 running, system/instance checks OK, SSM Online.
- RDS blogapp-dev available.
- Hai ASG min=1, desired=1, max=2; worker đều InService:
  - AZ 1a i-00dadc81290d5b080, node ip-10-10-10-18.ap-southeast-1.compute.internal.
  - AZ 1b i-085c9f434956a9431, node ip-10-10-11-163.ap-southeast-1.compute.internal.
- Ba node Ready; client/serving CSR mới tự Approved,Issued: csr-jxrtx, csr-qfg49, csr-lvrn5, csr-z6npc.
- Argo CD và monitoring tất cả Pod Ready; năm Rollout BlogApp Healthy/Ready1. Ba Application blogapp-dev/platform-monitoring-dev/platform-monitoring-config-dev Synced/Healthy.
- Ba PVC monitoring cũ Bound; cả ba VolumeAttachment attached=true trên worker AZ1a mới.
- Bốn Java scrape target up=1; ba rule health=ok/inactive sau startup. Receiver Slack được nạp, Secret mount có dữ liệu, config reload successful=1.
- Sau resume đã nghiệm thu Alertmanager -> Slack bằng alert test tạm: user xác nhận FIRING và RESOLVED, attempts/completed0->2, failed0; không còn alert test active, file tạm đã dọn. Kiểm tra cuối ba nodeReady/năm RolloutHealthy.

SSM preflight 15cb96f8-7750-43e9-9d25-84e3f9ac5819 Success; bootstrap Automation 45a1666c-4a43-4d21-b504-840908f1add0 (1a), 0b062ae6-bb25-480b-a03a-16c4e8c46893 (1b) Success. SSM health 4282dc6b-8f9f-46aa-b45a-7e0a0c38a378 Success; SSM b5d01d2d-374f-474b-b231-8530fc91113f Success xác nhận pending alert tạm thời lúc khởi động đã tự trở về inactive.

Không bootstrap lại credential, sửa source, sync/promote release hoặc gửi notification bằng tool trong thao tác bật máy. Bước hướng dẫn tiếp theo: người vận hành thêm script test notification có kiểm soát vào repo rồi chạy trong SSM. Test direct Alertmanager API chỉ nghiệm thu routing/delivery, không chứng minh ba rule Prometheus phát hiện lỗi thực tế.

## Lịch sử tắt dev sau triển khai Slack ngày 03/12

Xác minh cuối qua AWS API lúc 15:57:23 ngày 03/12/2026 giờ Việt Nam: completed=true.

- Control plane i-0d771914a601b65ce và automation host i-0927cd65cc13302d8: stopped.
- Hai ASG worker: min=0, desired=0, max=2; Instances rỗng. Worker1a i-0f091adfa4a71f17b và worker1b i-046dee9709c860d06 đã được ASG thu hồi; không còn EC2 dev pending/running/stopping/shutting-down.
- RDS blogapp-dev: stopped. AutomaticRestartTime AWS trả về 2026-12-10T08:56:22.897000+00:00, tương ứng 15:56:22 ngày 10/12/2026 giờ Việt Nam.
- Ba PVC monitoring vẫn Bound trước khi tắt. Ba EBS vol-066c54b5221a7446f (2Gi), vol-06b0d259cb91ce22a (2Gi), vol-0486009599cf677c8 (10Gi) đều available, Attachments rỗng ở lần xác minh cuối.
- Giữ Grafana Secret, Slack webhook Secret, age key và dữ liệu monitoring. Slack receiver đã triển khai và nạp thành công trước khi tắt; chưa nghiệm thu notification firing/resolved.
- NAT Gateway, ALB/NLB, EBS và storage/backup RDS tiếp tục phát sinh phí.

### Thứ tự và bằng chứng lần tắt sau Slack

Lưu snapshot capacity trước tắt: TEMP/blogapp-dev-shutdown-slack-before-20261203.json. Preflight SSM aaea4831-b762-42ed-8c38-2409541839cc Success: không có sync/job đang chạy, NTH Ready trên control plane, PVC Bound và providerID đúng hai worker; cordon hai node.

Đưa đúng hai ASG về min0/desired0 và stop automation host. SSM a7cc778b-6b57-44e9-950f-1f61b4d4a71b Success: drain cả hai worker bằng selector giữ EBS CSI controller, chờ toàn bộ VolumeAttachment rỗng, ba PVC vẫn Bound. AWS xác nhận ba volume available/unattached trước khi stop RDS.

SSM b6c62d05-84b0-46b2-b63b-417317910290 Success: kiểm tra VolumeAttachment rỗng rồi graceful delete hai CSI controller Pod với grace30 để lifecycle drain kết thúc; không sửa PDB hoặc force delete. Chờ ASG rỗng rồi stop control plane cuối cùng. Snapshot cuối: TEMP/blogapp-dev-shutdown-slack-final-20261203.json, completed=true.

### Bật lại sau lần tắt này

Start RDS và hai EC2 cố định; chờ control plane/automation sẵn sàng rồi khôi phục min=1/desired=1/max=2 cho từng ASG. Worker cũ đã terminated nên ASG tạo worker mới. Chờ CSR tự approve, ba node Ready, ba PVC attach đúng AZ và workload hồi phục. Không bootstrap lại Grafana/Slack Secret nếu còn tồn tại. Không apply saved Terraform plan cũ; refresh/review plan mới nếu dùng Terraform. Bước monitoring tiếp theo sau resume: nghiệm thu gửi FIRING và RESOLVED vào Slack.

## Lịch sử bật lại dev lúc 14:03 ngày 03/12

- Control plane i-0d771914a601b65ce và automation i-0927cd65cc13302d8 running; cả hai system/instance checks OK, SSM Online.
- RDS blogapp-dev available.
- Hai ASG min=1, desired=1, max=2; worker mới đều InService:
  - AZ 1a i-0f091adfa4a71f17b, node ip-10-10-10-214.ap-southeast-1.compute.internal.
  - AZ 1b i-046dee9709c860d06, node ip-10-10-11-169.ap-southeast-1.compute.internal.
- Ba node Ready. Worker client/serving CSR đều Approved,Issued tự động: csr-m9kr8, csr-vcbzb, csr-8lj5x, csr-cdsxz.
- Ba PVC monitoring vẫn Bound; cả ba EBS đã attach lại worker mới AZ 1a. Monitoring Ready đầy đủ: Grafana 3/3, Prometheus 2/2, Alertmanager 2/2, operator/KSM/node-exporters Ready.
- Argo CD tất cả Pod Ready. Cả năm Rollout BlogApp Healthy/Ready1.
- Prometheus API xác nhận bốn job api-gateway-server/userauthservice/postservice/commentservice có up=1 sau khi resume. ConfigMap dashboard blogapp-grafana-dashboard còn tồn tại.
- BlogApp, monitoring stack và monitoring config Application đều Synced/Healthy, reconciledAt mới ngày 03/12.

Bằng chứng SSM: 109c64ef-5ceb-49af-b604-db75bec401e6 (API readyz/PVC, Success); acb1c33f-c442-4db1-9350-ad4214e44d88 (node/CSR/PVC/VolumeAttachment/workloads, Success); 235160b6-2a4a-4424-88fe-cc0af0a7d967 (monitoring Ready và bốn scrape target up=1, Success); dc3d3557-a0fc-4892-ac8c-4cc64f3eba8f (ba Application Synced/Healthy, Success). SSM launch Automation 5341a6bb-dbc3-4e8c-8dac-1dea87461cc5 (1a), 10b50550-59e3-4892-9d80-61e13c1236db (1b).

Không bootstrap lại Grafana Secret; không sync/promote release thủ công, sửa source, thay đổi image digest hoặc tạo PVC mới trong thao tác bật máy. Bước hướng dẫn kế tiếp: thêm PrometheusRule qua GitOps, bắt đầu với cảnh báo mất metrics.

## Lịch sử tắt dev ngày 03/12 sau triển khai dashboard

Xác minh cuối qua AWS API lúc 12:31:32 ngày 03/12/2026 giờ Việt Nam: completed=true.

- Control plane i-0d771914a601b65ce và automation host i-0927cd65cc13302d8: stopped.
- Hai ASG blogapp-dev-workers-a12a4633e335c7b4578d7b00af và blogapp-dev-workers-1b-74989e8034e5e5038870908b26: min=0, desired=0, max=2; Instances rỗng.
- Worker trước khi tắt: AZ 1a i-0438d46596770d72c và AZ 1b i-072731e679b547e60 đã được ASG thu hồi; không còn EC2 dev pending/running/stopping/shutting-down.
- RDS blogapp-dev: stopped. AutomaticRestartTime AWS trả về 2026-12-10T05:29:11.835Z, tương ứng 12:29:11 ngày 10/12/2026 giờ Việt Nam.
- Ba PVC monitoring vẫn Bound tại thời điểm drain. EBS vol-066c54b5221a7446f (2Gi), vol-06b0d259cb91ce22a (2Gi), vol-0486009599cf677c8 (10Gi) đã xác nhận available, không còn attachment trước khi tắt control plane.
- Dashboard BlogApp đã được GitOps provision từ ConfigMap blogapp-grafana-dashboard trước khi tắt. Không reset Grafana Secret hoặc xóa dữ liệu.
- NAT Gateway, ALB/NLB, EBS và storage/backup RDS vẫn được giữ, tiếp tục phát sinh phí.

### Thứ tự và bằng chứng lần tắt này

SSM 1bb6fc66-6da6-495f-b4a8-7bb8b691a4de Success: không có sync operation hoặc migration đang chạy; cordon hai worker. Lưu capacity trước tắt tại TEMP/blogapp-dev-shutdown-dashboard-before-20261203.json, sau đó scale hai ASG về 0 và stop automation host.

SSM 085e7c92-e8e8-4e15-9096-cbe0268a2f91 Success: drain hai worker, giữ EBS CSI controller để detach dữ liệu; chờ VolumeAttachment rỗng, ba PVC vẫn Bound. Sau khi AWS xác nhận ba EBS available/unattached, stop RDS.

SSM 70fc041e-1ea4-4ac8-a722-4a2a18007799 Success: kiểm tra VolumeAttachment rỗng rồi graceful delete riêng hai Pod EBS CSI controller với grace 30 giây để lifecycle drain kết thúc, không sửa PDB hoặc force delete. Đợi ASG Instances rỗng, sau đó stop control plane cuối cùng.

Bằng chứng trạng thái cuối: TEMP/blogapp-dev-shutdown-dashboard-final-20261203.json. Hai EC2 cố định stopped, hai ASG rỗng min0/desired0/max2, RDS stopped; không còn EC2 dev đang hoạt động. Không có command quan sát shutdown đang chạy sau khi chốt trạng thái.

### Bật lại sau lần tắt này

Start RDS và hai EC2 cố định, đợi control plane/automation sẵn sàng rồi khôi phục min=1, desired=1, max=2 cho mỗi ASG. ASG tạo worker mới; không start worker đã terminated. Chờ CSR tự approve, node Ready và PVC attach đúng AZ, rồi xác nhận monitoring và BlogApp khỏe. Không bootstrap lại Grafana password nếu Secret còn tồn tại; không apply saved Terraform plan cũ.

## Lịch sử bật lại dev ngày 03/12

- Đã xác minh account947856326077, regionap-southeast-1, profileblogapp-dev trước thao tác.
- Control plane i-0d771914a601b65ce và automation i-0927cd65cc13302d8 running, system/instance status checks OK, SSM Online.
- RDS blogapp-dev available.
- Hai ASG đã khôi phục min1/desired1/max2, một worker mỗi AZ, đều InService:
  - AZ1a: i-0438d46596770d72c, node ip-10-10-10-61.ap-southeast-1.compute.internal, Ready.
  - AZ1b: i-072731e679b547e60, node ip-10-10-11-226.ap-southeast-1.compute.internal, Ready.
- Cả control plane và hai worker Ready. Client/serving CSR của worker mới đều Approved,Issued tự động (csr-m6vk6, csr-6pf7k, csr-vjm9r, csr-t77dl), không approve thủ công.
- Ba PVC monitoring vẫn Bound; cả ba VolumeAttachment đã attached=true trên worker1a. Kiểm tra tiếp theo qua SSM4b23b716-18a3-4424-8d53-5649ce59e8a7 xác nhận monitoring đã Ready đầy đủ: Prometheus2/2, Alertmanager2/2, Grafana3/3, operator/KSM/node-exportersReady.
- Argo CD tất cả Pod Ready (repo-server2/2, các Pod còn lại1/1). Cả năm Rollout BlogApp Healthy/Ready1 ở snapshot cuối.

Bằng chứng SSM: readiness9ad25616-5ea9-473e-8c8b-913f97b2867f Success (readyzok/CSR approverRunning), startup301b72f8-9edd-439a-b761-a7af20e9adeb Success (ba nodeReady/CSRissued/PVCretained). Bootstrap launch Automation70a81d7c-c3b4-42d8-ba0b-24b7ac00e8da (1a),3036c2cc-c337-4b99-8c75-c934669ac484 (1b). Kiểm tra EBS attachmentdf537740-af18-44a4-b5a6-13f168b9e607 Success: ba condition attached=true, cả ba nodeReady, Argo podsReady và năm RolloutHealthy. Không reset secret, không merge GitOps PR hoặc yêu cầu sync/promote release trong thao tác bật máy này. Không còn command quan sát đang chạy; snapshot đầu kết thúc kiểm tra còn monitoring khởi động, đã xác nhận Ready đầy đủ ở lần đối chiếu selector PodMonitor sau đó.

## Lịch sử tắt dev ngày 03/12

- Account đã xác minh: 947856326077; region ap-southeast-1.
- Control plane i-0d771914a601b65ce và automation host i-0927cd65cc13302d8: stopped.
- Hai ASG worker: min=0, desired=0, max=2, Instances rỗng. Worker 1a i-0660657933b9865d7 và 1b i-0b68b42bad7d3756e: terminated.
- RDS blogapp-dev: stopped. AutomaticRestartTime AWS trả về 2026-12-09T19:06:46.885Z, tương ứng 02:06:46 ngày 10/12/2026 giờ Việt Nam.
- Ba PVC monitoring vẫn Bound. EBS vol-066c54b5221a7446f (2Gi), vol-06b0d259cb91ce22a (2Gi), vol-0486009599cf677c8 (10Gi) đã xác nhận available, Attachments rỗng trước khi tắt control plane.
- NAT Gateway, ALB/NLB, EBS, storage/backup RDS và các dịch vụ giữ lại vẫn phát sinh phí; yêu cầu này chỉ tắt máy/ASG/RDS, không destroy hạ tầng.

### Thứ tự và bằng chứng thao tác

Preflight SSM fd76d24d-3eb9-4199-9c13-c420dd9efb34 xác nhận mọi Application Synced/Healthy, không operation sync đang chạy, ba migration Job Complete. Monitoring đã triển khai và ba volume đang attach worker 1a.

Cordon hai worker (SSM4bc82829-ea55-43dd-92fd-48eb1927bb25), lưu capacity trước tắt vào TEMP/blogapp-dev-shutdown-20261203-before.json, rồi scale đúng hai ASG về0. Tắt automation host. Trong khi ASG chờ xả kết nối load balancer, drain worker1a trước để dừng Prometheus/Alertmanager/Grafana; drain worker1b với selector loại ebs-csi-controller để giữ bộ điều khiển detach (SSM49f8ee45-27c0-44e6-9636-bd1b61c62e35 Success).

Sau khi VolumeAttachment rỗng và app đã dừng, yêu cầu stop RDS. PDB EBS CSI giữ replica cuối trong lifecycle drain; graceful delete CSI pods với grace30 chỉ sau kiểm tra không còn VolumeAttachment (SSM101cb2d2-f01f-4b85-b5b9-8eb99518920c Success), không đổi PDB/không force delete. NTH hoàn tất lifecycle hook, cả hai ASG rỗng; kiểm tra AWS EBS available rồi mới stop control plane.

Kiểm tra cuối AWS API lúc 02:07 ngày 03/12/2026 giờ Việt Nam: completed=true, hai EC2 cố định stopped, hai worker terminated, không có EC2 dev pending/running/stopping/shutting-down, hai ASG rỗng với min0/desired0/max2, RDS stopped. Bằng chứng trạng thái cuối được ghi tại TEMP/blogapp-dev-shutdown-final-20261203.json. Không xóa PVC/EBS, database, namespace hoặc Terraform state; không sửa application source.

### Khi bật lại

Start RDS và hai EC2 cố định, đợi control plane/automation sẵn sàng rồi khôi phục min1/desired1 cho mỗi ASG (max2). Worker cũ đã terminated nên ASG tạo worker mới; không dùng start-instances cho worker cũ. Không apply saved plan cũ; review plan mới nếu dùng Terraform. Monitoring đã được triển khai, Grafana Secret còn trên cluster: không bootstrap lại password nếu Secret đang tồn tại. Giữ age key và các secret vận hành như cũ; chờ PVC gắn lại node đúng AZ.

## Lịch sử bật lại ngày 02/12

Kiểm tra AWS và SSM ngày 02/12 sau khi người vận hành chạy lệnh bật lại:

- RDS blogapp-dev available; control plane i-0d771914a601b65ce và automation i-0927cd65cc13302d8 running, EC2 checks đều OK, SSM Online.
- ASG 1a/1b min 1/desired 1/max 2, không suspended process. Worker mới 1a i-0660657933b9865d7/IP 10.10.10.239; 1b i-0b68b42bad7d3756e/IP 10.10.11.241; cả hai InService, Node Ready.
- SSM Automation bootstrap d0f1945b-35e1-403c-9985-e75b5dfe2c75 và cf97af8b-bff9-4396-b0d8-fc0e5d34ba29 đều Success. Client CSR mới auto approve; serving csr-r85zp và csr-g85d8 có reason kubelet-serving cert validated và certificate đã issued.
- Calico trên cả hai worker Running/Ready; hai ALB target healthy.
- Snapshot workload gần nhất còn đang khởi động: frontend/comment Ready, một số backend Running nhưng chưa Ready; Argo repo-server/Dex còn initializing, application-controller chưa Ready; EBS CSI controller 0/2, Metrics Server 1/1. Chưa kết luận toàn bộ ứng dụng sẵn sàng hoặc triển khai monitoring tiếp.
- Trạng thái Application Synced/Healthy trong snapshot vẫn có reconciledAt từ trước lần tắt. Đây là cache cũ trong khi controller đang khởi động, không dùng làm bằng chứng tất cả workload đã khỏe sau resume.

Bằng chứng read-only SSM: df9e711e-88fb-4531-958c-51edb7f2f2a7 (node/CSR/apps), f07414c8-93d5-42c9-a959-79990aca5ae7 (Ready/Calico), 898dcd91-2f6f-4fc8-bdb0-08cd7690bc0d (workload snapshot).

## Bằng chứng lần tắt trước

- Hai ASG min=0/desired=0/max=2, danh sách Instances rỗng sau drain.
- Worker 1a i-0ae815ea3c8b10224 và worker 1b i-004b4a51a3a53758e đã terminated.
- Control plane i-0d771914a601b65ce và automation host i-0927cd65cc13302d8 đã xác nhận stopped qua EC2 API.
- RDS MySQL blogapp-dev đã xác nhận stopped. AutomaticRestartTime do AWS trả về: 2026-12-08T20:49:12.089Z, tương ứng 03:49:12 ngày 09/12/2026 giờ Việt Nam.

Kiểm tra cuối qua AWS API đã đạt: đúng hai EC2 cố định stopped, không có EC2 dev pending/running/stopping/shutting-down trong bộ lọc tag; cả hai ASG min 0/desired 0/max 2, Instances rỗng; RDS stopped. Bằng chứng cục bộ ở TEMP/blogapp-dev-shutdown-final-20261202.json. Không còn process theo dõi shutdown đang chạy.

## Bằng chứng và xử lý drain

SSM preflight 1f67aa38-4d08-48da-92f6-5ab8aa11d2c7 Success: không có VolumeAttachment hoặc monitoring workload, NTH chạy trên control plane. ALB deregistration chờ xả kết nối trước khi worker sang Terminating:Wait; sau đó log xác nhận NTH evict workload.

Pod ebs-csi-controller-5968c9d486-xgwml cuối bị PDB giữ lại. Vì đây là tắt toàn bộ dev, đã kiểm tra lại VolumeAttachment rỗng rồi delete riêng Pod này với grace-period 30, không force, không sửa PDB hoặc policy Argo. SSM fc1ec462-1e81-41dc-8479-ccae7ae3988e Success/rc=0 xác nhận thao tác; NTH/ASG tiếp tục thu hồi cả hai worker mà không manual complete lifecycle hook.

## Hướng dẫn của lần tắt trước (lịch sử)

- Hai ASG trước khi nghỉ đều min 1/desired 1/max 2, mỗi ASG cố định một AZ. Khôi phục capacity tương ứng sau khi RDS/control plane/automation sẵn sàng; không chỉ start worker EC2 đã terminated.
- Config Terraform vẫn giữ steady min 1 mỗi AZ, runtime ASG min 0 là chủ ý tắt dev. Không apply lại saved plan cũ; cần refresh/review plan mới nếu dùng Terraform khôi phục.
- CSR approver đã nghiệm thu auto approval CSR mới; root và sáu Application nền tảng đã auto-sync/self-heal, prune false. Monitoring vẫn manual.
- Infra PR #12 đã apply bốn rule TCP 9100. Monitoring namespace/project đã bootstrap, Secret Grafana chưa tồn tại ở lần đọc trước khi tắt và stack chưa deploy. Bước tiếp tục là tạo bootstrap Secret quản trị Grafana rồi sync chart monitoring 94.2.2 theo hướng dẫn.
- RDS tự khởi động lại sau tối đa bảy ngày dừng liên tục; storage/backup và các dịch vụ mạng giữ lại vẫn cần theo dõi chi phí. Không tạo lịch hoặc automation mới trong yêu cầu tắt lần này.

Tài liệu RDS: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_StopInstance.html


## Sự cố worker và kiểm tra cuối sau triển khai Slack ngày 03/12

Trong lúc sync Slack monitoring, worker1a i-0f091adfa4a71f17b/IP10.10.10.214 mất heartbeat Kubernetes và không thực thi SSM command dù EC2 checks OK. Đã reboot riêng worker này, giữ nguyên instance/EBS; không thay ASG capacity hoặc xóa data. Kubelet/containerd khởi động lại, node về Ready. Chưa xác định nguyên nhân gốc của đợt mất heartbeat, không kết luận OOM hoặc lỗi cấu hình Slack.

Kiểm tra cuối SSM ea94cf3e-0adc-46e9-81eb-282a418fef55: cả ba nodeReady; bốn Java scrape targetup1 và ba Prometheus rule healthok/inactive. Năm Rollout Healthy/Ready1, ba PVC monitoring Bound (SSM eea1e1cc-baaf-4692-9c64-32a0e0941e56). Sync cuối fdf12a76-5aaa-4cb3-89ee-652e0167abb3 xác nhận platform-monitoring-dev Synced/Healthy/Succeeded, Alertmanager2/2Ready, receiverSlack đã nạp và reloadsuccessful1. EC2/RDS/ASG vẫn được giữ bật như phiên resume hiện tại.


## Nghiệm thu Slack delivery tối03/12

Run slack-temp-20261203153007-3de2c1, SSMfinal199c2226-e6d7-40b7-9d01-3eabb0489cbe Success lúc 22:38:47 03/12/2026 giờVN: attempted/completed2, failed0, active test0, tempstate removed. User xác nhận cả FIRING/RESOLVED. Ba nodeReady/năm RolloutHealthy; dev vẫn bật. Không đổi capacity/Secret/rule/config. Bằng chứng và phương pháp trong blog-gitops/docs/slack-alerts.md. Chưa nghiệm thu phát hiện lỗi thực tế của ba rule Prometheus.
