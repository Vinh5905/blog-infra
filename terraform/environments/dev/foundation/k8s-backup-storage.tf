locals {
  k8s_backup_bucket_name = "blogapp-dev-k8s-backup-${var.aws_account_id}-${var.aws_region}"
}

module "k8s_backup_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "5.17.0"

  bucket        = local.k8s_backup_bucket_name
  force_destroy = false

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  control_object_ownership = true
  object_ownership         = "BucketOwnerEnforced"

  attach_deny_insecure_transport_policy = true

  versioning = {
    enabled = true
  }

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  # Retain scheduled backups for seven days.
  # Preserve existing manual DR backups and SOPS key backups.
  lifecycle_rule = [
    {
      id      = "abort-incomplete-backup-uploads"
      enabled = true

      filter = {
        prefix = ""
      }

      abort_incomplete_multipart_upload_days = 1
    },
    {
      id      = "expire-scheduled-k8s-backups"
      enabled = true

      filter = {
        prefix = "scheduled/"
      }

      expiration = {
        days = 7
      }

      noncurrent_version_expiration = {
        noncurrent_days = 3
      }
    },
    {
      id      = "cleanup-scheduled-backup-delete-markers"
      enabled = true

      filter = {
        prefix = "scheduled/"
      }

      expiration = {
        expired_object_delete_marker = true
      }
    }
  ]

  tags = {
    Name = local.k8s_backup_bucket_name
  }
}
