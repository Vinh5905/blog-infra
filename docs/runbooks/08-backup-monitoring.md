# Giám sát backup Kubernetes dev độc lập với cluster

Ngày nghiệm thu 17/12/2026, giờ Việt Nam. Phạm vi dev, ap-southeast-1. Mã nguồn uploader trên main tại 52495de (PR #23). Phần monitoring triển khai từ nhánh feat/backup-monitoring. Kiểm tra trạng thái thực trước mỗi lần vận hành.

## Kiến trúc và ranh giới tin cậy

1. [Playbook 60](../../ansible/playbooks/60-k8s-backup.yml) cài [backup.py](../../ansible/files/k8s-backup/backup.py), hai public key, service và timer. Control plane dùng crictl để lấy snapshot, đóng gói PKI và cấu hình recovery, mã hóa riêng bằng GPG. Timer chạy 00, 06, 12, 18 UTC và có Persistent. Khi tắt máy, snapshot bị bỏ lỡ không thể tái tạo chính xác sau khi bật.
2. Role control plane ghi bốn object mã hóa và checksum dưới scheduled/etcd và scheduled/recovery. Mỗi thư mục con dùng cùng ID UTC. Chỉ sau bốn lệnh thành công, script ghi scheduled/markers/<ID>/_SUCCESS. Lịch sử thủ công và SOPS ngoài scheduled/ được giữ riêng. Bản hiện hành đủ điều kiện hết hạn sau 7 ngày, bản cũ sau 3 ngày kể từ khi trở thành noncurrent. Lifecycle không đảm bảo luôn còn ít nhất một bản hợp lệ.
3. [Terraform Foundation](../../terraform/environments/dev/foundation/k8s-backup-monitoring.tf) tạo EventBridge Scheduler gọi [monitor.handler](../../terraform/environments/dev/foundation/lambda/backup-monitor/monitor.py) mỗi 15 phút. Role chỉ liệt kê prefix scheduled/ của bucket dự kiến, đọc hạn bảo trì, ghi log và metrics vào BlogApp/Backup. Lambda không cần private key hoặc quyền GetObject. Monitor chạy được khi Kubernetes hỏng nhưng phụ thuộc vào tài khoản và region AWS.
4. Lambda gom tên và kích thước object qua các trang S3, duyệt ID giảm dần. LatestAttempt là lần có ít nhất một object nhận diện được. LastComplete là bộ mới nhất có đủ năm tên, kích thước dương. Tuổi tính từ ID UTC. Nếu không có bản hoàn chỉnh, không phát giá trị tuổi giả. Một lần lỗi trước PUT đầu tiên chỉ được phát hiện qua tuổi backup. Marker thiếu có 15 phút chờ, marker có mặt nhưng thiếu file được coi là lỗi ngay ở lượt kiểm tra tiếp theo.
5. CloudWatch gửi chuyển trạng thái qua SNS đến [notify.handler](../../terraform/environments/dev/foundation/lambda/backup-monitor/notify.py). Role notify đọc riêng SecureString /blogapp/dev/backup/slack-webhook. Chỉ cho phép HTTPS đến hooks.slack.com, không theo redirect, không log URL. Không gửi OK lần đầu. SNS/Lambda có thể retry nên vẫn có khả năng nhận trùng.
6. Webhook đã được chép từ Secret monitoring/monitoring-slack-webhook, key webhook-url, với sự đồng ý của chủ môi trường. SecureString nằm ngoài Terraform. Khi xoay webhook phải cập nhật cả hai nơi, chúng không tự đồng bộ. Nếu dựng mới hãy nhập trực tiếp bằng giao diện Parameter Store với Type SecureString trước khi apply. Không truyền URL trong tham số CLI, tfvars, log hoặc Git.

## Đọc alarm

| Tín hiệu | Điều kiện và cách xử lý |
|---|---|
| BackupIncomplete | Không đủ file sau grace hoặc bộ có marker nhưng thiếu file. Tìm đúng ID và kiểm tra log uploader. |
| BackupStale | Tuổi trên 7 giờ. So sánh lịch timer và thời điểm LastComplete. |
| BackupCritical | Trên 12 giờ hoặc không có bộ hoàn chỉnh. Cảnh báo 7 giờ vẫn duy trì nếu bản cũ còn tồn tại. Kiểm tra phiên bản S3 và khả năng DR ngay. |
| BackupMonitorHeartbeat | Không gửi được heartbeat qua hai kỳ 900 giây, missing được coi là breaching. CloudWatch có thể dùng điểm cũ trong cửa sổ đánh giá. Không cam kết báo đúng phút thứ 30. |
| monitor-errors | Lambda báo Errors trong kỳ 5 phút. Kiểm tra IAM, thông số SSM, Scheduler và log. AccessDenied phải nổi lỗi, không được diễn giải là bucket rỗng. |
| notify-errors | Kiểm tra trực tiếp CloudWatch. Không gửi lỗi notifier về chính notifier để tránh vòng lặp. Hiện chưa có kênh cảnh báo dự phòng. |

Dùng dimension Environment=dev. Xem thêm BackupComplete, BackupArtifactCount, BackupAgeSeconds, NoCompleteBackup và MaintenanceMode. Các cờ cảnh báo backup dùng Maximum trong kỳ 900 giây nên có thể chậm trở về OK. Khi thấy RESOLVED cần đối chiếu LastComplete và MaintenanceMode. Thao tác bảo trì có thể làm alarm hết điều kiện ngay cả khi chưa tạo backup mới.

## Vận hành trong Git Bash tại repo root

Kiểm tra profile dev trước khi chạy. Lệnh kiểm tra chỉ đọc.

~~~bash
aws sts get-caller-identity --profile default --query Account --output text
~~~

~~~bash
aws scheduler get-schedule --profile default --region ap-southeast-1 --name blogapp-dev-backup-check --query '[State,ScheduleExpression]'
~~~

~~~bash
aws cloudwatch describe-alarms --profile default --region ap-southeast-1 --alarm-name-prefix blogapp-dev-backup- --query 'MetricAlarms[].[AlarmName,StateValue]' --output table
~~~

~~~bash
MSYS_NO_PATHCONV=1 aws logs tail /aws/lambda/blogapp-dev-backup-monitor --profile default --region ap-southeast-1 --since 1h
~~~

~~~bash
MSYS_NO_PATHCONV=1 aws logs tail /aws/lambda/blogapp-dev-backup-notify --profile default --region ap-southeast-1 --since 1h
~~~

### Khi chủ động tắt dev

Dùng [script bảo trì](../../scripts/backup-maintenance.sh) trước khi stop. Tham số là Unix epoch UTC, 0 nghĩa là tắt bảo trì. Terraform bỏ qua thay đổi value do người vận hành quản lý. Script nhận 1–23 giờ. Lambda từ chối thời hạn hơn 24 giờ. Không suy luận maintenance chỉ từ EC2 stopped. Đây là thao tác thủ công, không tự móc vào lệnh stop EC2.

~~~bash
bash scripts/backup-maintenance.sh status
~~~

Ví dụ cho một đợt nghỉ 12 giờ, tính cả thời gian khởi động. Chờ metric MaintenanceMode = 1 nếu cần xác nhận trước khi dừng.

~~~bash
bash scripts/backup-maintenance.sh pause 12
~~~

Trong thời gian này vẫn kiểm tra metadata và heartbeat. Ba cảnh báo incomplete, stale, critical được miễn tạm thời. Khi bật lại, kiểm tra timer chạy bù và LastComplete mới rồi bỏ bảo trì ngay. Nếu không có backup mới, không gia hạn để che sự cố.

~~~bash
bash scripts/backup-maintenance.sh clear
~~~

### Khi có lỗi

Trên control plane, xác minh đúng host trước khi xem timer.

~~~bash
sudo systemctl list-timers blogapp-k8s-backup.timer --all --no-pager
~~~

~~~bash
sudo journalctl -u blogapp-k8s-backup.service -n 40 --no-pager
~~~

- Thiếu marker sau khi nâng cấp uploader: đối chiếu quyền PutObject cho đúng năm ARN, đặc biệt scheduled/markers/<ID>/_SUCCESS. Xử lý lỗi rồi tạo bộ mới. Không tự tạo marker để đánh dấu một lượt lỗi.
- S3 có dữ liệu nhưng monitor báo lỗi: xem prefix ListBucket, ExpectedBucketOwner, quyền GetParameter và deadline bảo trì. Kiểm tra thời gian UTC của máy nếu ID ở tương lai.
- Alarm đổi trạng thái nhưng Slack im lặng: xem lịch sử action, subscription SNS, quyền invoke, notify-errors và log Slack accepted. Xác minh tên và phiên bản SecureString, không in plaintext. Kiểm tra webhook sau khi xoay.
- Khi cần rollback, tắt lịch và xử lý alarm heartbeat trong cùng cửa sổ thay đổi đã duyệt, hoàn nguyên riêng cấu hình monitor bằng Git/Terraform. Review plan để bảo vệ bucket, role uploader và backup gốc. Không destroy toàn bộ foundation. Nếu bỏ hẳn integration, xử lý riêng SecureString theo chính sách giữ bí mật.

## Kiểm thử và bằng chứng

Chạy offline từ repo root, không cần Boto3.

~~~bash
python -B -m unittest discover -s terraform/environments/dev/foundation/lambda/backup-monitor -v
~~~

~~~bash
python -B -m unittest discover -s ansible/files/k8s-backup -v
~~~

Chỉ chạy lại drill khi đã thông báo cho kênh và được đồng ý. Cần Boto3, quyền CloudWatch và đúng profile dev. Script tạo metric độ phân giải cao và alarm tạm, không ghi S3. Có chi phí metric và alarm. Nếu tiến trình bị ngắt ngoài finally, kiểm tra và dọn đúng alarm có ID vừa in.

~~~bash
AWS_PROFILE=default python scripts/drill-backup-monitor.py --send-drill
~~~

| Bằng chứng | Kết quả 17/12/2026 (ICT) |
|---|---|
| Backup thật 20261217T070545Z | Bước 8.4 kiểm đủ 5 object, SHA256, giải mã, hash etcd và 21 file recovery. |
| Lambda đọc S3 thật | 14:42:39 thấy đúng ID, 4 artifact và marker, tuổi 2213 giây. CloudWatch AWS/Scheduler InvocationAttemptCount = 1 trong phút 14:43, nhóm default chỉ có lịch blogapp-dev-backup-check. Lambda chạy lúc 14:43:13 và đọc đúng bộ trên. |
| Drill d5dec4ee | Metadata giả thiếu một file rồi khôi phục. CloudWatch ALARM 14:43:12, OK 14:43:52. SNS thực thi thành công cả hai lần. Slack trả ok lúc 14:43:19 và 14:43:53. Không xác minh người nhận đã đọc. |
| Drill heartbeat 1caf9c3a | Hai kỳ 10 giây riêng, tắt action. Mất dữ liệu chuyển ALARM 14:44:58, cấp lại metric chuyển OK 14:45:18. Cả hai alarm thử đã được xóa. |
| Regression | 15 test monitor và notifier, 6 test uploader đều đạt. Bao gồm 7h, 12h, mất file, thiếu marker, AccessDenied, maintenance và hết hạn, URL lạ và lỗi Slack. |
| Terraform | 23 resource mới. Tinh chỉnh escalation cập nhật hai Lambda và chạy lại invocation kiểm tra. Plan cuối không thay đổi. |

Các bài mất file, thiếu marker, lỗi API và maintenance dùng fixture. Không tắt cluster, không thay đổi backup thật để tạo lỗi. Monitor không kiểm được nội dung ciphertext, chữ ký, khả năng giải mã hoặc restore. Tiếp tục diễn tập restore định kỳ. Chi phí custom metric, alarm và log vẫn phát sinh kể cả khi tắt EC2. Theo dõi chi phí dev và giữ log Lambda 14 ngày.
