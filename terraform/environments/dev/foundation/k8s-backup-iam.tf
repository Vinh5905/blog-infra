locals {
  # Match the length and separators of the UTC backup ID (YYYYMMDDTHHMMSSZ).
  k8s_backup_id_pattern = "????????T??????Z"
}

data "aws_iam_policy_document" "control_plane_backup_upload" {
  # Temporary compatibility with the currently deployed backup script.
  # Remove after scheduled uploads and recovery validation succeed.
  statement {
    sid     = "UploadKubernetesBackupArtifacts"
    effect  = "Allow"
    actions = ["s3:PutObject"]

    resources = [
      "${module.k8s_backup_bucket.s3_bucket_arn}/etcd/${local.k8s_backup_id_pattern}/etcd.db.gpg",
      "${module.k8s_backup_bucket.s3_bucket_arn}/etcd/${local.k8s_backup_id_pattern}/etcd.db.gpg.sha256",
      "${module.k8s_backup_bucket.s3_bucket_arn}/recovery/${local.k8s_backup_id_pattern}/recovery-keys.tar.gz.gpg",
      "${module.k8s_backup_bucket.s3_bucket_arn}/recovery/${local.k8s_backup_id_pattern}/recovery-keys.tar.gz.gpg.sha256",
    ]
  }

  # Scheduled backups managed by S3 Lifecycle.
  statement {
    sid     = "UploadScheduledKubernetesBackupArtifacts"
    effect  = "Allow"
    actions = ["s3:PutObject"]

    resources = [
      "${module.k8s_backup_bucket.s3_bucket_arn}/scheduled/etcd/${local.k8s_backup_id_pattern}/etcd.db.gpg",
      "${module.k8s_backup_bucket.s3_bucket_arn}/scheduled/etcd/${local.k8s_backup_id_pattern}/etcd.db.gpg.sha256",
      "${module.k8s_backup_bucket.s3_bucket_arn}/scheduled/recovery/${local.k8s_backup_id_pattern}/recovery-keys.tar.gz.gpg",
      "${module.k8s_backup_bucket.s3_bucket_arn}/scheduled/recovery/${local.k8s_backup_id_pattern}/recovery-keys.tar.gz.gpg.sha256",
    ]
  }
}

resource "aws_iam_role_policy" "control_plane_backup_upload" {
  name   = "blogapp-dev-k8s-backup-upload"
  role   = aws_iam_role.control_plane.name
  policy = data.aws_iam_policy_document.control_plane_backup_upload.json
}
