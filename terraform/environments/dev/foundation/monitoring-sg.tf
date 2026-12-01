locals {
  node_exporter_scrape_targets = {
    workers       = aws_security_group.worker.id
    control_plane = aws_security_group.control_plane.id
  }
}

resource "aws_vpc_security_group_egress_rule" "worker_to_node_exporter" {
  for_each = local.node_exporter_scrape_targets

  security_group_id            = aws_security_group.worker.id
  referenced_security_group_id = each.value
  description                  = "Workers scrape node-exporter metrics"

  ip_protocol = "tcp"
  from_port   = 9100
  to_port     = 9100
}

resource "aws_vpc_security_group_ingress_rule" "node_exporter_from_workers" {
  for_each = local.node_exporter_scrape_targets

  security_group_id            = each.value
  referenced_security_group_id = aws_security_group.worker.id
  description                  = "Receive node-exporter scrape requests from workers"

  ip_protocol = "tcp"
  from_port   = 9100
  to_port     = 9100
}