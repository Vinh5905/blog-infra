# So sánh chi phí dev khi chạy và khi nghỉ

Mục tiêu là đo số tiền thực tế theo ngày UTC. [Lịch sử nguồn](dev-power-state.md) giúp chọn khoảng đo. Bảng dưới là danh mục đối chiếu, chưa có số liệu hóa đơn mới.

| Nhóm | Khi chạy | Khi nghỉ cần kiểm |
|---|---|---|
| EC2 và ASG | Control plane, máy vận hành, worker theo giờ chạy | Đối chiếu instance thực sự stopped hoặc terminated, desired và volume còn giữ |
| RDS | Instance, storage, I/O theo cấu hình, backup | Kiểm trạng thái, lịch tự khởi động lại, storage và backup |
| Mạng | NAT Gateway, load balancer, địa chỉ IPv4 công cộng và dữ liệu | Kiểm gateway và LB còn được cấp phát, không giả định traffic thấp làm mất phí theo giờ |
| Lưu trữ | EBS, snapshot, S3 state, bản backup và version cũ | Kiểm dung lượng, lifecycle và volume available trước khi lập kế hoạch dọn |
| Vận hành | CloudWatch, Lambda, KMS và request liên quan | Kiểm log retention, alarm, lịch kiểm backup và khóa còn dùng |

## Chọn kỳ đo theo lịch sử dev

Ngày 19/12/2026 có cả thao tác tắt và bật. Lúc tắt, hai ASG về min và desired bằng 0, ba worker bị terminate, control plane, máy automation và RDS chuyển sang stopped. PVC vẫn được giữ. Dùng mốc này để nhận diện khoản phí còn lại. Loại ngày chuyển trạng thái khỏi mẫu ngày nghỉ trọn vẹn sau khi quy đổi sang UTC.

## Lấy số liệu

1. Xác nhận tài khoản dev. Mở Billing → Cost Explorer, chọn Daily và Unblended cost. Chọn hai khoảng bằng nhau đã có dữ liệu đầy đủ, loại ngày chuyển trạng thái. Ghi khoảng [Start, End) và đơn vị tiền.
2. Nhóm theo Service, sau đó Usage type cho nhóm cao nhất. Ưu tiên tag dự án đã kích hoạt. Nếu dùng chung tài khoản, tách khoản chưa phân bổ và ghi rõ phạm vi. Đối chiếu cả dịch vụ toàn cục.
3. Xuất bản tổng hợp đã loại ID tài khoản. Tách credits, refund, thuế và phí một lần. Kiểm dữ liệu estimated trước khi ký. Số dư credit cần xem trang Credits riêng.

| Kỳ UTC | Trạng thái | Số ngày đủ | Compute | DB | Mạng | Lưu trữ và vận hành | Chưa phân bổ | Tổng/ngày |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Chưa lấy | Chạy | — | — | — | — | — | — | — |
| Chưa lấy | Nghỉ | — | — | — | — | — | — | — |

Tổng/ngày bằng tổng các khoản cùng phạm vi chia số ngày. Tiết kiệm mỗi ngày nghỉ bằng mức chạy trừ mức nghỉ. Ước tính tháng bằng số ngày chạy nhân mức chạy cộng số ngày nghỉ nhân mức nghỉ. Nếu bật tắt trong ngày, dùng thêm kỳ hỗn hợp cùng lịch. Không cộng hai lần các khoản cố định đã nằm trong mức ngày.

Trước khi tối ưu, xác định phụ thuộc của SSM, backup và kết nối ra ngoài. Đánh giá plan và đường khôi phục riêng. Không xóa tài nguyên chỉ vì thấy phát sinh phí.
