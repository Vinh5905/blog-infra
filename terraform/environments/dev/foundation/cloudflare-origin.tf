locals {
  # Source: https://www.cloudflare.com/ips-v4
  cloudflare_ipv4_cidrs = toset([
    "173.245.48.0/20",
    "103.21.244.0/22",
    "103.22.200.0/22",
    "103.31.4.0/22",
    "141.101.64.0/18",
    "108.162.192.0/18",
    "190.93.240.0/20",
    "188.114.96.0/20",
    "197.234.240.0/22",
    "198.41.128.0/17",
    "162.158.0.0/15",
    "104.16.0.0/13",
    "104.24.0.0/14",
    "172.64.0.0/13",
    "131.0.72.0/22",
  ])
}

resource "aws_vpc_security_group_ingress_rule" "alb_cloudflare_https" {
  for_each = local.cloudflare_ipv4_cidrs

  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTPS from Cloudflare ${each.value}"

  cidr_ipv4   = each.value
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
}

resource "aws_vpc_security_group_ingress_rule" "alb_cloudflare_http" {
  for_each = local.cloudflare_ipv4_cidrs

  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTP redirect from Cloudflare ${each.value}"

  cidr_ipv4   = each.value
  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80
}
