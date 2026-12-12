# Phục hồi Terraform state dev

Mục tiêu là nối lại đúng địa chỉ Terraform với tài nguyên AWS đang tồn tại. Khôi phục state không hoàn tác các thay đổi trên AWS. Nếu chỉ sửa nhầm code, kiểm tra lịch sử Git và plan trước khi cân nhắc phục hồi state.

## 1. Khoanh vùng

Tạm dừng CI và người đang ghi vào root bị ảnh hưởng. Ghi giờ UTC, workspace, commit và thay đổi chưa commit, phiên bản Terraform, lần apply cuối và người xử lý. Không dùng lại saved plan cũ. Nếu gặp lock, kiểm tra chủ lock và tiến trình trước, không bỏ qua khóa.

| Root | Key đã xác nhận cho workspace default |
|---|---|
| bootstrap/state | bootstrap/state.tfstate |
| terraform/environments/dev/foundation | dev/foundation.tfstate |
| terraform/environments/dev/cluster | dev/cluster.tfstate |

Ví dụ bên dưới chỉ dành cho foundation. Với root khác, xác nhận backend và biến riêng. Không dùng cấu hình foundation để init cluster hay bootstrap.

## 2. Tìm bản ứng viên trên S3

Dùng Bash trên Mac từ root blog-infra, trên ổ đĩa mã hóa. Dùng cùng phiên shell cho các khối lệnh. Nếu lỗi thì dừng, giữ kín dữ liệu đã tải và xử lý theo bảng cuối.

```bash
set -euo pipefail
umask 077
export AWS_PROFILE=blogapp-dev AWS_REGION=ap-southeast-1 AWS_PAGER=""
export TF_WORKSPACE=default
root="$PWD/terraform/environments/dev/foundation"
bucket=$(awk -F'"' '$1=="bucket"{print $2}' "$root/backend.hcl")
account=$(awk -F'"' '$1=="allowed_account_ids"{print $2}' "$root/backend.hcl")
key=dev/foundation.tfstate
test "$bucket" = "blogapp-dev-tfstate-$account-$AWS_REGION"
test "$(aws sts get-caller-identity --query Account --output text)" = "$account"
test "$(aws s3api get-bucket-versioning --bucket "$bucket" --query Status --output text)" = Enabled
work=$(mktemp -d)
printf 'Thư mục riêng %s\n' "$work"
aws s3api list-object-versions --bucket "$bucket" --prefix "$key" |
  jq --arg k "$key" '{versions:[.Versions[]? | select(.Key==$k) | {VersionId,LastModified,IsLatest,Size}],markers:[.DeleteMarkers[]? | select(.Key==$k) | {VersionId,LastModified,IsLatest}]}'
```

Đối chiếu VersionId với thời điểm sự cố và lịch sử apply. Lọc đúng Key để tránh lấy cả .tflock. Nếu IsLatest là delete marker thì tìm bản dữ liệu trước marker. Nếu bản hiện hành còn đọc được, lưu riêng VersionId và tải bản đó làm đường lui trước khi sửa.

```bash
read -r -p "VersionId ứng viên: " version
test -n "$version"
aws s3api get-object --bucket "$bucket" --key "$key" --version-id "$version" \
  "$work/candidate.tfstate" > "$work/metadata.json"
jq -e --arg v "$version" --argjson n "$(wc -c < "$work/candidate.tfstate")" \
  '.VersionId==$v and .ContentLength==$n' "$work/metadata.json"
jq -e '(.lineage|type)=="string" and (.serial|type)=="number" and (.resources|type)=="array"' "$work/candidate.tfstate"
jq '{terraform_version,serial,lineage,managed:([.resources[] | select(.mode=="managed") | .instances[]] | length)}' "$work/candidate.tfstate"
shasum -a 256 "$work/candidate.tfstate"
```

Giữ kết quả trong hồ sơ riêng. Đối chiếu lineage với bản tốt đã biết của cùng root. Serial chỉ có ý nghĩa trong cùng lineage. SHA-256 vừa tính làm mốc cho các lần sao chép sau. Không in toàn bộ state, không đưa state, tfvars, plan hoặc log chứa bí mật vào Git.

## 3. Thử trên backend local

Dùng bản cấu hình đã review khớp hạ tầng thực tế, đúng phiên bản CLI và lockfile. Kiểm tra lại nếu cấu trúc repo thay đổi. Với foundation hiện tại chỉ backend.tf khai báo backend S3. Trong bản sao tạm, bỏ riêng file đó và dùng backend local mặc định. Chạy với quyền đọc hạ tầng, tách khỏi mọi TF_DATA_DIR hoặc đối số CLI tự thêm.

```bash
unset TF_DATA_DIR TF_CLI_ARGS TF_CLI_ARGS_init TF_CLI_ARGS_plan
lab="$work/lab"
mkdir "$lab"
for f in "$root"/*.tf; do
  if [ "${f##*/}" != backend.tf ]; then cp "$f" "$lab/"; fi
done
cp "$root/.terraform.lock.hcl" "$lab/"
cp "$work/candidate.tfstate" "$lab/terraform.tfstate"
terraform -chdir="$lab" init -input=false -lockfile=readonly
terraform -chdir="$lab" state list > "$work/addresses.txt"
rc=0
terraform -chdir="$lab" plan -input=false -var-file="$root/dev.tfvars" \
  -no-color -detailed-exitcode > "$work/plan.txt" 2>&1 || rc=$?
printf 'Plan exit code %s\n' "$rc"
```

Đọc plan riêng trên máy. Mã 0 là không có diff dự kiến, 1 là lỗi, 2 là có diff cần phân tích. So khớp địa chỉ, ID và tài nguyên đã biết trên AWS, kể cả tài nguyên mà cả code lẫn state cũ đều thiếu. Không apply trong lab. Nếu thiếu ánh xạ, tìm bản gần hơn hoặc lập phương án import từng tài nguyên đã xác minh.

Ví dụ ngày 12/12/2026, serial 35 và 36 có cùng 148 instance quản lý. Serial 34 thiếu 7 tài nguyên S3 và 1 policy IAM. Không chọn cố định các serial này cho sự cố tương lai.

## 4. Phục hồi thật khi có quyết định ghi backend

1. Xác nhận quyền thực hiện, giữ nguyên khoảng dừng ghi, kiểm lại lock, VersionId hiện hành hoặc marker và đường lui. Nếu có ghi mới, dừng và đánh giá lại.
2. Nếu state bị xóa hoặc hỏng, người vận hành được cấp quyền có thể dùng S3 CopyObject với nguồn chỉ đích danh VersionId đã kiểm chứng, đích đúng bucket và key cũ. Giữ mã hóa theo backend đích và kiểm tra KMS key tương ứng. Việc này tạo phiên bản mới, bỏ qua cơ chế khóa và kiểm tra lineage/serial của Terraform. Chỉ thực hiện khi đã loại trừ ghi đồng thời. Không xóa lịch sử phiên bản.
3. Kiểm tra VersionId mới, tải lại, so SHA-256 với ứng viên và xác nhận lineage/serial. Tại root thật đã init đúng S3 backend, xác nhận workspace rồi chạy plan mới với biến đúng. Dừng nếu có create, replace, destroy hoặc thay đổi ngoài dự kiến. Không chạy apply chỉ để kiểm thử.
4. Nếu chọn nhầm, giữ dừng ghi và kiểm tra lại bản đường lui theo cùng quy trình. Chỉ mở lại CI sau khi xác nhận quyền quản lý tài nguyên. Ghi thời gian, kết quả plan, phạm vi còn thiếu. Dọn bản sao tạm và log nhạy cảm theo quy trình lưu giữ nội bộ.

## 5. Xử lý lỗi

| Hiện tượng | Cách xử lý |
|---|---|
| State trống hoặc plan muốn tạo lại hàng loạt | Dừng. Kiểm tra tài khoản, bucket, key, workspace, delete marker và backend đã init trước khi suy luận mất state. |
| AccessDenied | Kiểm tra phiên SSO, role, bucket policy, s3:ListBucketVersions và s3:GetObjectVersion. Với SSE-KMS kiểm tra kms:Decrypt trên đúng khóa của phiên bản cần đọc, cả IAM và key policy. |
| KMS Disabled hoặc PendingDeletion | Nhờ quản trị KMS xác minh lý do. Nếu được phép, hủy lịch xóa khi còn kịp và bật lại khóa. Nếu khóa đã bị xóa vĩnh viễn, tìm bản độc lập có thể giải mã. Tạo khóa mới không giải mã được bản cũ. |
| Lineage khác hoặc serial đích cao hơn | Không sửa tay JSON hay dùng state push -force. Kiểm tra nhầm root, workspace hoặc có lần ghi mới. |
| Không còn bản dùng được | Tìm bản dự phòng độc lập. Nếu không có, kiểm kê AWS, đối chiếu Git rồi import tài nguyên vào state phục hồi riêng và review plan trước khi chuyển đổi. |

Tham khảo [S3 version recovery](https://docs.aws.amazon.com/AmazonS3/latest/userguide/RestoringPreviousVersions.html), [S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3), [state push](https://developer.hashicorp.com/terraform/cli/commands/state/push), [plan](https://developer.hashicorp.com/terraform/cli/commands/plan) và [KMS key states](https://docs.aws.amazon.com/kms/latest/developerguide/key-state.html).
