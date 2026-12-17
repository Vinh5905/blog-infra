#!/usr/bin/env bash
# Run before a planned dev stop or after a fresh backup on startup.
set -euo pipefail
aws_dev() {
  MSYS_NO_PATHCONV=1 aws --profile "${AWS_PROFILE:-default}" --region ap-southeast-1 --no-cli-pager "$@"
}
[[ "$(aws_dev sts get-caller-identity --query Account --output text)" == 925271162060 ]] || exit 1
key=/blogapp/dev/backup/maintenance-until
case "${1:-}" in
  status)
    aws_dev ssm get-parameter --name "$key" --query Parameter.Value --output text
    exit ;;
  clear) until_epoch=0 ;;
  pause)
    [[ "${2:-}" =~ ^([1-9]|1[0-9]|2[0-3])$ ]] || { echo 'Expected 1-23 hours'; exit 2; }
    until_epoch=$(($(date -u +%s) + $2 * 3600)) ;;
  *) echo "Usage: $0 status | pause HOURS | clear"; exit 2 ;;
esac
aws_dev ssm put-parameter --name "$key" --value "$until_epoch" --type String --overwrite --query Version
echo "maintenance-until=$until_epoch"
