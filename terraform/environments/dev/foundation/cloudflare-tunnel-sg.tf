# Cloudflare Tunnel outbound connectivity.
#
# Workers running cloudflared establish outbound connections
# to Cloudflare Edge using QUIC (UDP) or HTTP/2 (TCP).
#
# Official endpoint list:
# https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/configure-tunnels/tunnel-with-firewall/

locals {
  cloudflare_tunnel_edge_ipv4 = toset([
    # region1.v2.argotunnel.com
    "198.41.192.167",
    "198.41.192.67",
    "198.41.192.57",
    "198.41.192.107",
    "198.41.192.27",
    "198.41.192.7",
    "198.41.192.227",
    "198.41.192.47",
    "198.41.192.37",
    "198.41.192.77",

    # region2.v2.argotunnel.com
    "198.41.200.13",
    "198.41.200.193",
    "198.41.200.33",
    "198.41.200.233",
    "198.41.200.53",
    "198.41.200.63",
    "198.41.200.113",
    "198.41.200.73",
    "198.41.200.43",
    "198.41.200.23",
  ])

  cloudflare_tunnel_egress = {
    for pair in setproduct(
      ["tcp", "udp"],
      local.cloudflare_tunnel_edge_ipv4
    ) :
    "${pair[0]}-${pair[1]}" => {
      protocol = pair[0]
      cidr     = "${pair[1]}/32"
    }
  }
}

resource "aws_vpc_security_group_egress_rule" "worker_cloudflare_tunnel" {
  for_each = local.cloudflare_tunnel_egress

  security_group_id = aws_security_group.worker.id
  description       = "BlogApp dev Cloudflare Tunnel edge"

  ip_protocol = each.value.protocol
  cidr_ipv4   = each.value.cidr

  from_port = 7844
  to_port   = 7844
}