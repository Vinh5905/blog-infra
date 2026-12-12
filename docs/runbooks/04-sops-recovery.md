# Phục hồi khóa SOPS dev từ S3

Dành cho người được phép giải mã Secrets của blog-gitops. Chạy trên Mac tin cậy có mã hóa ổ đĩa, từ thư mục gốc blog-gitops. Cần Bash, AWS CLI, GnuPG, age, SOPS và quyền đọc hai object dưới sops/<ID>/. Nhận mật khẩu GPG qua kênh riêng. Không dùng mật khẩu của etcd hoặc hai khóa age dành cho automation.

Bộ ngày 12/12/2026 dùng ID 20261212T133355Z. Sau khi rotate, chọn đúng bộ tương ứng với recipient của revision Git cần phục hồi. Lấy tên bucket từ output k8s_backup_bucket_name của foundation. Xác nhận nguồn và phiên bản với người bàn giao. Checksum nằm cùng bucket chỉ giúp phát hiện sai lệch, không xác thực độc lập nguồn gốc.

## 1. Tải bản mã và kiểm tra

Mở Bash tương tác riêng bằng lệnh bash. Dùng cùng phiên đến hết quy trình. Không bật xtrace, không chạy trong CI. Nếu lệnh lỗi, Bash dừng và dọn thư mục tạm.

```bash
set -euo pipefail
umask 077
export AWS_PROFILE=blogapp-dev AWS_REGION=ap-southeast-1 AWS_PAGER=""
account=947856326077
bucket="blogapp-dev-k8s-backup-$account-$AWS_REGION"
prefix=sops/20261212T133355Z
name=blogapp-dev.agekey.gpg
manifest="$PWD/environments/dev/secrets.enc.yaml"
test -f "$manifest"
test "$(aws sts get-caller-identity --query Account --output text)" = "$account"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
for file in "$name" "$name.sha256"; do
  aws s3api get-object --bucket "$bucket" --expected-bucket-owner "$account" \
    --key "$prefix/$file" "$work/$file" --query VersionId --output text
done
(cd "$work" && shasum -a 256 "$name" | cmp -s - "$name.sha256")
echo "SHA-256 OK"
```

Nếu VersionId khác hồ sơ riêng của lần backup, dừng để kiểm tra. Khi cần phiên bản cụ thể, thêm --version-id với ID riêng của từng object vào get-object và dùng quyền s3:GetObjectVersion.

## 2. Giải mã và thử với đúng khóa

Nhập mật khẩu trong pinentry. Thử trong HOME tạm để tránh dùng nhầm khóa đã cài trên Mac. Không hiển thị nội dung khóa hoặc YAML đã giải mã.

```bash
GPG_TTY=$(tty)
export GPG_TTY
export GNUPGHOME="${GNUPGHOME:-$HOME/.gnupg}"
mkdir -p -m 700 "$GNUPGHOME"
gpgconf --launch gpg-agent
key="$work/blogapp-dev.agekey"
gpg --no-options --no-symkey-cache --output "$key" --decrypt "$work/$name"
chmod 600 "$key"
recipient=$(age-keygen -y "$key")
grep -Fq -- "$recipient" "$manifest"
env -i PATH="$PATH" HOME="$work" SOPS_AGE_KEY_FILE="$key" \
  sops decrypt "$manifest" >/dev/null
echo "SOPS decrypt OK"
```

Nếu chỉ thử nghiệm, chạy exit ngay để dọn thư mục tạm. Khi phục hồi thật trên máy mới, làm bước 3 trước khi thoát.

## 3. Cài khóa trên máy mới, không ghi đè

```bash
dest="$HOME/.config/sops/age/blogapp-dev.agekey"
mkdir -p -m 700 "$(dirname "$dest")"
( set -C; cat "$key" > "$dest" )
chmod 600 "$dest"
cmp -s "$key" "$dest"
echo "Key installed"
exit
```

Trong phiên mới đặt export SOPS_AGE_KEY_FILE="$HOME/.config/sops/age/blogapp-dev.agekey" khi dùng SOPS. Thao tác này chỉ phục hồi trên Mac. Việc thay Secret argocd-cmp-age trên cluster là thay đổi riêng.

## Xử lý lỗi

| Dấu hiệu | Cách xử lý |
|---|---|
| AccessDenied hoặc NoSuchKey | Kiểm tra phiên AWS, đúng account, prefix, quyền đọc từng object và VersionId. Không mở public. |
| Không hiện SHA-256 OK | Dừng, lấy lại đúng cặp file và đối chiếu phiên bản. Không giải mã file chưa kiểm tra. |
| No agent running hoặc Timeout | Dùng Terminal tương tác, kiểm tra thư mục GnuPG, GPG_TTY và gpgconf --launch gpg-agent. |
| Bad session key | Xác nhận đúng mật khẩu bộ SOPS. Nếu mất mật khẩu, tìm bản khóa độc lập được phép sử dụng. |
| Không khớp recipient hoặc SOPS báo lỗi MAC | Kiểm tra revision, khóa tương ứng và tính toàn vẹn ciphertext. Không bỏ qua MAC. |
| File đích đã có | Giữ nguyên file cũ, xác minh recipient và quyết định đường dẫn riêng. |

Sau rotate, người giữ khóa chạy bash scripts/backup-sops-dev.sh từ blog-infra. Ghi ID, VersionId, SHA Git và kết quả vào hồ sơ bàn giao riêng. Giữ bộ cũ khi vẫn cần đọc lịch sử Git.
