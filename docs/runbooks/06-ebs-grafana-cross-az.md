# Nghiệm thu EBS Snapshot và phục hồi PVC Grafana khác AZ

**16/12/2026 ICT · Singapore · Đạt ở lớp storage và SQLite.** Bản phục hồi chạy trong Pod kiểm chứng tại 1a. Grafana gốc tiếp tục dùng EBS ở 1b. Chưa diễn tập mất AZ thật, khởi động Grafana thứ hai hoặc chuyển traffic. Đây là hồ sơ thực hành trên dev, các ID dưới đây chỉ dùng đối chiếu lịch sử.

## Phạm vi và bằng chứng

| Thuộc tính | Nguồn | Bản thử |
|---|---|---|
| Namespace | monitoring | dr-lab |
| Pod | monitoring-grafana | grafana-dr-verify |
| Claim | monitoring-grafana | grafana-dr-pvc |
| PV | pvc-a84533ee-e53a-4c28-96c7-a2e8dbccbd65 | grafana-dr-pv |
| EBS | vol-05f09142bb20ce804 | vol-0b620714c3c58c425 |
| AZ | ap-southeast-1b | ap-southeast-1a |
| Dữ liệu | ext4, 2 GiB gp3 mã hóa, khoảng 56 MiB đã dùng | ext4, 2 GiB gp3 mã hóa, mount chỉ đọc trong container |

Snapshot `snap-0f5beb7f469faf616` thuộc lớp standard. AWS ghi nhận ngày 15/12 UTC từ 22:09:56.127 đến 22:10:40.212, tức **44,085 giây**. Script phát hiện completed sau 51 giây, bao gồm thời gian gọi API và chờ giữa các lần kiểm tra. Kích thước 2 GiB là dung lượng volume, không dùng làm số byte snapshot bị tính phí.

## Các bước tái hiện có kiểm soát

1. Kiểm tra account, region, context, worker đích, chi phí và quyền. Từ Pod lấy claim, PV, volumeHandle, filesystem, node và AZ. So khớp với DescribeVolumes. Không dùng lại ID trong bảng để thao tác.
2. Ghi mốc dữ liệu. Grafana 13.3.2 distroless thiếu df, ls, du và sh. Trên worker qua SSM, so khớp serial thiết bị với volumeHandle. Đọc SQLite mode=ro, tạo marker duy nhất, sync filesystem và lưu SHA-256 bên ngoài volume. Không đưa database, khóa hay thông tin đăng nhập vào Git.
3. Tạo snapshot khi Grafana vẫn ghi dữ liệu. Đây là crash-consistent. Sync không đảm bảo nhất quán giao dịch của ứng dụng. Chờ completed, kiểm mã hóa, ID nguồn và tag Purpose=ebs-dr-drill.
4. Tạo gp3 từ snapshot tại AZ có worker đích. Gắn tag quản lý CSI ngay lúc tạo cho volume thử. Với static PV, dùng driver ebs.csi.aws.com, volumeHandle mới, ext4, ReadWriteOnce, Retain và nodeAffinity theo topology.ebs.csi.aws.com/zone. Dành claimRef cho dr-lab/grafana-dr-pvc. Hai phía đặt storageClassName rỗng, PVC chỉ định volumeName.
5. Bound chỉ xác nhận liên kết. Kiểm Pod được xếp đúng AZ, VolumeAttachment attached=true, EC2 in-use đúng worker. Khi gặp FailedAttachVolume, log ebs-plugin báo 403. Bản thử thiếu tag `ebs.csi.aws.com/cluster=true` mà AmazonEBSCSIDriverPolicyV2 kiểm tra. Đã bổ sung tag đúng volume, CSI tự retry. Không sửa policy và không attach thủ công.
6. Mount bản thử tại /restore chỉ đọc. Pod Python chạy UID 472, không mount token tài khoản dịch vụ. Kiểm từng lớp trước khi dọn. Nếu SQLite cần replay journal, sao chép đầy đủ DB và các file WAL, SHM hoặc journal liên quan sang vùng tạm riêng có quyền ghi. Giữ nguyên bản gốc và không dùng immutable để bỏ qua WAL.

## Kiểm chứng trong lúc Pod thử còn chạy

Dùng k trên control plane dev. Dừng nếu sai context hoặc volume. Hai lệnh sau dùng cho lần diễn tập có cùng tên Pod và đường dẫn.

~~~bash
k -n dr-lab exec grafana-dr-verify -- sha256sum /restore/ebs-dr-marker.txt
~~~

~~~bash
k -n dr-lab exec -i grafana-dr-verify -- python - <<'PY'
import sqlite3
with sqlite3.connect("file:/restore/grafana.db?mode=ro", uri=True) as db:
    if db.execute("PRAGMA integrity_check").fetchall() != [("ok",)]:
        raise SystemExit("SQLite integrity failure")
    if db.execute("PRAGMA foreign_key_check").fetchone():
        raise SystemExit("Foreign key violation")
    for table in ("dashboard", "data_source", "user", "org", "migration_log"):
        print(table, db.execute("SELECT COUNT(*) FROM " + table).fetchone()[0])
    print(db.execute("SELECT name, type FROM data_source ORDER BY name").fetchall())
PY
~~~

| Phép kiểm | Kết quả và giới hạn |
|---|---|
| SHA-256 marker | Cả hai bản cùng `b2d862c87e9c467911629cd8182a91e3030e212fcc92757f330af471a36f8b5a`. Chỉ xác nhận file mẫu |
| SQLite | quick_check nguồn OK, integrity_check bản thử OK, 0 lỗi khóa ngoại trên bản thử |
| Dữ liệu | Cùng 0 dòng dashboard, 4 datasource và 1 user. Không kết luận về dashboard provisioned từ bảng này |
| Datasource bản thử | Alertmanager, Loki, Prometheus, Tempo. Chưa kiểm kết nối thật |
| Chỉ đo trên bản thử | 1 org, 728 dòng migration_log. Chưa so với nguồn |

**RPO/RTO.** Không có mốc sự cố thật, giao dịch cuối và thời điểm phục vụ lại. Chưa xác nhận RPO/RTO toàn trình. Lần tiếp theo đặt mục tiêu trước, ghi UTC lúc mất dịch vụ giả lập, dữ liệu cuối đã commit, lúc cấp volume, attach, Ready và smoke thành công. Tách thời gian xử lý IAM khỏi thời gian AWS tạo volume.

## Cleanup và xác minh

- Xóa Pod thử, đợi detach. Xóa PVC, quan sát PV Released. Xóa PV Retain, xác nhận EBS vẫn available. Sau đó mới xóa volume khôi phục và snapshot thử theo ID và tag. Trước khi bỏ snapshot phải kiểm tra không còn nhu cầu phục hồi từ mốc đó.
- Đã kiểm tra lại AWS. Không còn volume thử và snapshot thử trong danh sách hoạt động. EBS gốc vẫn in-use. Không còn PV thử, VolumeAttachment thử hoặc namespace dr-lab. File marker đã được xóa đúng mount, grafana.db vẫn còn. Grafana 3/3 Running, 0 restart, PVC gốc Bound.
- Nếu kiểm chứng lỗi, giữ snapshot để điều tra, dừng thao tác xóa và không chuyển traffic. Ghi thời hạn dọn để kiểm soát chi phí. Snapshot của bài này đã xóa, không phải bản backup định kỳ.

Hồ sơ phỏng vấn tương ứng ở blog-gitops, mục docs/troubleshooting, số 48 (Distroless) và 49 (IAM 403). Xem thêm [nghiệm thu dev](../04-nghiem-thu-va-van-hanh.md).
