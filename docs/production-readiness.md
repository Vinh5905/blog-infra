# Giới hạn của dev và lộ trình production

Bảng này phân biệt các giới hạn đã biết với đề xuất cần kiểm chứng. Ưu tiên P0 trước khi phục vụ người dùng thật, P1 trước khi tăng tải. Chốt yêu cầu sẵn sàng, dữ liệu và ngân sách cùng chủ hệ thống trước khi chọn kiến trúc.

| Ưu tiên | Điểm phụ thuộc và ảnh hưởng | Phương án nâng cấp | Điều kiện nghiệm thu |
|---|---|---|---|
| P0 | Một control plane kiêm etcd. Khi mất máy, điều phối và cập nhật cluster bị gián đoạn | Đánh giá control plane quản lý hoặc cụm nhiều thành viên có quorum và endpoint dự phòng | Mất một thành viên trong lab, API và scheduling vẫn hoạt động |
| P0 | Ba database logic trên một RDS có chung phạm vi sự cố | Xác minh Multi-AZ và cửa sổ PITR, lập ngân sách kết nối khi Blue và Green cùng chạy | Đo reconnect và kiểm tính nhất quán sau failover trên môi trường thử |
| P0 | Một số workload một replica, EBS gắn với AZ | Xem xét nhiều replica cho dịch vụ stateless, topology spread, PDB và capacity dự phòng. Lập phương án riêng cho dữ liệu | Thử mất worker, đo lỗi và thời gian phục hồi. Kiểm PVC tại AZ đích |
| P0 | Mất khóa hoặc tài khoản quản trị ảnh hưởng khả năng restore | Tách quyền lưu và khôi phục, bảo quản khóa độc lập, đánh giá bản sao khác tài khoản | Khôi phục bằng người vận hành dự phòng, đạt [mục tiêu đã duyệt](recovery-objectives.md) |
| P0 | Quyền dashboard dùng chung và origin dựa vào CIDR | Đánh giá xác thực origin riêng, quyền theo người dùng và audit | Kiểm yêu cầu hợp lệ, sai quyền và khả năng truy vết từng thao tác |
| P1 | Hai pool có trần capacity và tải Green tạm thời | Đo CPU, RAM, kết nối DB và thời gian cấp node trước khi điều chỉnh | Đạt SLO khi deploy dưới tải, có số đo [chi phí](cost-dev.md) |
| P1 | Dev chưa chứng minh quy trình phát hành nhiều môi trường | Tách account, state, Secret và quyền approval, chuyển cùng digest đã duyệt | Có bằng chứng staging, rollback tương thích schema và diễn tập trực ca |

## Quyết định phát hành

Với mỗi mục, ghi người phụ trách, quyết định, rủi ro chấp nhận, liên kết bài thử và ngày đánh giá lại. Chưa có kết quả thì để mở. Bài [Final Acceptance](final-acceptance-dev.md) chỉ đánh giá phạm vi dev.
