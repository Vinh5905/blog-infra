#!/usr/bin/env bash
# Run interactively on the key owner's Mac. Never pass the password via CLI.
set -euo pipefail
umask 077
export AWS_PROFILE=blogapp-dev AWS_REGION=ap-southeast-1 AWS_PAGER=""
account=947856326077
bucket="blogapp-dev-k8s-backup-$account-$AWS_REGION"
key="$HOME/.config/sops/age/blogapp-dev.agekey"
[[ -s "$key" && ! -L "$key" ]] || { echo "Missing or invalid key file" >&2; exit 1; }
[[ -t 0 ]] || { echo "Run this script in an interactive terminal." >&2; exit 1; }
GPG_TTY=$(tty)
export GPG_TTY
# --no-options can skip home creation on the first run.
export GNUPGHOME="${GNUPGHOME:-$HOME/.gnupg}"
mkdir -p -m 700 "$GNUPGHOME"
gpgconf --launch gpg-agent
[[ $(aws sts get-caller-identity --query Account --output text) == "$account" ]] || exit 1
[[ $(aws s3api get-bucket-versioning --bucket "$bucket" --query Status --output text) == Enabled ]] || exit 1
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
name=blogapp-dev.agekey.gpg
prefix="sops/$(date -u +%Y%m%dT%H%M%SZ)"
gpg --no-options --no-symkey-cache --symmetric --cipher-algo AES256 --output "$name" "$key"
shasum -a 256 "$name" > "$name.sha256"
printf 'Destination: s3://%s/%s/\n' "$bucket" "$prefix"
for file in "$name" "$name.sha256"; do
  aws s3api put-object --bucket "$bucket" --key "$prefix/$file" --body "$file" \
    --expected-bucket-owner "$account" --if-none-match '*' --checksum-algorithm SHA256 \
    --query VersionId --output text
done
mkdir verify
for file in "$name" "$name.sha256"; do
  aws s3api get-object --bucket "$bucket" --key "$prefix/$file" \
    --expected-bucket-owner "$account" "verify/$file" >/dev/null
  cmp -s "$file" "verify/$file"
done
cd verify
shasum -a 256 -c "$name.sha256"
gpg --no-options --no-symkey-cache --decrypt "$name" | cmp -s - "$key"
echo "PASS: S3 download and GPG round trip"
