# RDS PITR và phục hồi chọn lọc 1.000 bài viết

**Đạt ngày 16/12/2026 (ICT)** trên MySQL dev tại Singapore. Đã khôi phục đúng 1.000 cặp `(id, title)` vào bảng thử nghiệm `pitr_lab.posts` trên `blogapp-dev`. Ứng dụng giữ endpoint cũ. Bản tạm đã xóa. Bảng thử trên nguồn vẫn còn tại lần xác minh cuối.

## Sự cố và quyết định

Giả lập xóa nhầm sau khi đã commit dữ liệu mẫu. Đổi endpoint sang bản cũ có thể khiến ứng dụng không thấy các giao dịch hợp lệ phát sinh sau mốc phục hồi. Nhóm dùng [RDS PITR](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_PIT.html) để dựng **toàn bộ instance** tại một thời điểm, sau đó chỉ chép các dòng đã xác minh về bảng đích. Không chuyển traffic, không khôi phục đè ba schema nghiệp vụ.

## Bằng chứng thời gian

Các mốc UTC dưới đây thuộc **15/12/2026**, tương ứng sáng 16/12 tại Việt Nam. Checkout infra lúc ghi hồ sơ là `4d27524`. Bài này chạy thủ công qua CLI, SSM và PyMySQL.

| UTC | Bằng chứng | Ý nghĩa |
|---|---|---|
| 21:22:52 | Restore point chọn sau commit 10 giây | Thời điểm muốn quay về |
| 21:25:18 | CLI thấy LatestRestorableTime = 21:23:13 | Mốc đã nằm trong cửa sổ lưu giữ 1 ngày trước khi xóa |
| 21:32:36 | CloudTrail RestoreDBInstanceToPointInTime | AWS nhận yêu cầu |
| 21:39:06 | RDS Events báo Restored từ blogapp-dev về 21:22:52 | Khoảng 6 phút 30 giây từ yêu cầu đến sự kiện |
| 21:43:37 | RDS Events kết thúc backup của bản tạm | Sự kiện riêng, không dùng thay thời điểm available |

**Giới hạn đo lường.** Đã quan sát cả hai instance available. Thiếu mốc lần đầu thấy available, giờ commit xóa và giờ xác minh sau phục hồi. Chưa tính được thời gian chờ đến available hay thời gian phục hồi toàn trình. Không suy ra RPO bằng 0 từ việc tìm lại đủ dữ liệu mẫu. RPO và RTO là mục tiêu cần đặt trước. Lần sau ghi cả giờ phát hiện, giờ phục hồi dịch vụ, giao dịch cuối khôi phục được và đối chiếu với mục tiêu.

## Quy trình và điều kiện dừng

1. Xác nhận danh tính dev và region. Tạo schema riêng, bảng InnoDB gồm id khóa chính và title. Seed id 1–1000 với title từ `PITR demo 0001` đến `PITR demo 1000`. Commit, lấy UTC từ MySQL, chọn mốc sau commit và trước thao tác xóa. Dùng mốc mới cho mỗi lần diễn tập.
2. Kiểm tra cửa sổ. Chỉ giả lập xóa khi mốc đã qua và nằm giữa EarliestTime và LatestTime. Kiểm tra đúng bảng, nội dung, trigger và khóa ngoại. Xóa trong transaction, xác nhận đúng 1.000 dòng bị ảnh hưởng và bảng trống sau commit.
3. Restore sang `blogapp-dev-pitr-lab`, Single-AZ, db.t4g.micro, private, cùng subnet group và parameter group. Dùng SG riêng, chỉ cho máy automation vào TCP 3306. Ghi ID rule outbound bổ sung để thu hồi chính xác. Không mở Internet cho DB.
4. Khi available, nối hai tunnel SSM qua automation host. Cổng local 19306 tới nguồn, 19307 tới bản tạm. Xác minh TLS bằng CA RDS và hostname thật, kiểm định danh AWS và hai server UUID khác nhau. Không ghi mật khẩu hoặc dữ liệu nghiệp vụ ra log. Bản tạm chứa toàn bộ DB nên cần bảo vệ như nguồn.
5. Đọc PITR trong transaction chỉ đọc. Đối chiếu từng cặp id và title với mẫu, xác nhận nguồn có 0 dòng. Trước INSERT, mở transaction SERIALIZABLE trên nguồn, khóa và kiểm lại bảng đích bằng SELECT FOR UPDATE, kiểm InnoDB và trigger. Dừng nếu có dữ liệu khác dự kiến. Dùng INSERT tham số hóa, so lại đủ 1.000 dòng rồi mới COMMIT. Sai trước commit thì ROLLBACK. Nếu mất kết nối lúc commit, đọc lại trước khi thử lại.
6. Mở kết nối mới và so từng dòng với PITR. Sau cleanup kiểm lại bằng mẫu ban đầu. Với bảng thật có dữ liệu mới, phải lập danh sách ID thiếu, kiểm quan hệ cha con và xung đột trước khi nhập. Không dùng quy trình bảng trống này cho bảng nghiệp vụ.

## Đối chiếu kết quả

| Điểm kiểm tra | Kết quả |
|---|---|
| Sau khi xóa trên nguồn | ROWS_AFTER_COMMIT=0 |
| Trước khi chép | PITR đúng 1.000 dòng, nguồn 0 |
| Sau khi chép, kiểm tra độc lập | ORIGINAL=1000, original matches PITR |
| Sau cleanup | Nguồn available, khớp đủ 1.000 cặp với mẫu |

Lần 16/12 chưa kiểm lại Flyway và smoke trên bản phục hồi. Kết quả 18 phút 34 giây trong [lịch sử lần 12/12](../tien-do-dev.md) thuộc lần diễn tập khác.

## Kiểm tra lại bằng Git Bash

Dùng profile dev đã xác minh. Các lệnh này chỉ đọc. Sau cleanup, lệnh liệt kê chỉ còn nguồn. Cửa sổ PITR thay đổi theo thời gian.

```bash
aws sts get-caller-identity --query Account --output text
```

```bash
aws rds describe-db-instance-automated-backups --region ap-southeast-1 --db-instance-identifier blogapp-dev --query 'DBInstanceAutomatedBackups[].RestoreWindow' --output table
```

```bash
aws rds describe-db-instances --region ap-southeast-1 --query 'DBInstances[].[DBInstanceIdentifier,DBInstanceStatus,PubliclyAccessible]' --output table
```

```sql
SELECT COUNT(*), MIN(id), MAX(id),
       SUM(BINARY title = BINARY CONCAT('PITR demo ', LPAD(id, 4, '0')))
FROM pitr_lab.posts;
```

Kỳ vọng 1000, 1, 1000, 1000 với khóa chính id. Sau khi so khớp đã đóng tunnel 19307, xóa instance thử, bỏ final snapshot của bản thử và thu hồi rule tạm cùng SG riêng. AWS trả về 0 snapshot và không có automated backup giữ lại cho instance thử. Không xóa backup nguồn. Không chạy lại bước so hai DB khi đã xóa bản tạm.
