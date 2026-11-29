# Checkov baseline cho môi trường dev

Ngày review 30/11/2026. Workflow được review tại commit `d2244f1`.

## Phạm vi CI

Các PR vào `main` chạy ba check bắt buộc.

- `Terraform validation gate` kiểm tra định dạng và validate ba root
  `bootstrap/state`, `terraform/environments/dev/foundation` và
  `terraform/environments/dev/cluster`.
- `Ansible syntax gate` kiểm tra cú pháp toàn bộ playbook.
- `Checkov Terraform gate` quét `terraform/` và `bootstrap/state/`.

Checkov sử dụng phiên bản `3.3.21`. Policy `CKV_AWS_24` và `CKV_AWS_25`
chặn cấu hình mở SSH/RDP public. Các policy khác được ghi vào báo cáo
để review.

Mỗi lượt quét phải có tài nguyên và không có parsing error.
Workflow lưu hai báo cáo JSON trong artifact `checkov-terraform`.

Scanner sử dụng `--skip-download`. Phạm vi đánh giá là code trong repo,
với giới hạn nhận diện tài nguyên được tạo bên trong module Registry.

## Kết quả baseline

| Đường dẫn | Resources | Passed checks | Failed checks | Parsing errors |
| --- | --- | --- | --- | --- |
| `terraform/` | 115 | 563 | 24 | 0 |
| `bootstrap/state/` | 2 | 5 | 2 | 0 |

Đây là số lượt kiểm tra. Một tài nguyên có thể có nhiều findings.

Hai báo cáo đã được tải và đối chiếu từ
[Checkov run 46287495732](https://github.com/Vinh5905/blog-infra/actions/runs/46287495732).

## Findings được ghi nhận cho dev

| Check ID | Số lượng | Đánh giá và quyết định |
| --- | --- | --- |
| `CKV_TF_1` | 12 | Các module Registry đã pin phiên bản cụ thể. Giữ cách pin hiện tại cho dev. |
| `CKV2_AWS_5` | 6 | Security Group được tham chiếu qua module hoặc output foundation sang cluster. Code có liên kết tới ALB, NLB, RDS và EC2/ASG. Đối chiếu plan khi thay đổi các liên kết này. |
| `CKV2_AWS_64` | 3 | Các KMS key chưa khai policy tường minh. AWS áp dụng default key policy cho phép quản lý quyền qua IAM của account. Ghi nhận giới hạn này cho dev và review lại khi thay đổi quyền truy cập key. |
| `CKV_AWS_28` | 1 | Bảng `worker_launch_locks` lưu khóa điều phối tạm thời có TTL. Chấp nhận chưa bật PITR cho bảng này. |
| `CKV_AWS_119` | 1 | Bảng khóa điều phối dùng mã hóa mặc định của DynamoDB. Chấp nhận chưa sử dụng customer-managed KMS key. |
| `CKV_AWS_26` | 1 | SNS topic cảnh báo worker launch chưa bật mã hóa. Chấp nhận cho cảnh báo trạng thái dev. Cần review lại nếu payload bổ sung thông tin nhạy cảm. |
| `CKV_AWS_260` | 1 | ALB mở HTTP port 80 để redirect HTTP 301 sang HTTPS port 443. |
| `CKV_AWS_394` | 1 | Data source kiểm tra AZ khả dụng. VPC sử dụng danh sách `var.availability_zones` đã chỉ định. Review danh sách khi thay đổi topology. |

Tổng cộng 26 findings.

Các quyết định trên áp dụng cho tài nguyên và mục đích sử dụng đã review.
Khi PR làm thay đổi tài nguyên liên quan, người review đối chiếu lại lý do
với cấu hình mới. Findings tiếp tục xuất hiện trong artifact để theo dõi.

AWS mô tả mã hóa mặc định của DynamoDB tại
[DynamoDB encryption at rest](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/EncryptionAtRest.html).
Cơ chế default key policy được mô tả tại
[AWS KMS default key policy](https://docs.aws.amazon.com/kms/latest/developerguide/key-policy-default.html).

## Quy trình thay đổi hạ tầng

1. Tạo PR và kiểm tra cả ba check CI.
2. Review findings và Terraform plan cho root bị ảnh hưởng.
3. Sau merge, tạo plan từ commit `main` chuẩn bị triển khai.
4. Review và apply đúng saved plan đã duyệt.
5. Lưu kết quả triển khai phục vụ nghiệm thu dev.

CI xanh xác nhận các điều kiện kiểm tra đang được enforce.
Khả năng triển khai và hoạt động thực tế được đối chiếu qua plan,
kết quả apply và kiểm tra chức năng môi trường dev.
