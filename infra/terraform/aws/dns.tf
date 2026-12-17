# The hosted zone is created by the Route 53 domain registration, so it is read, not managed.
data "aws_route53_zone" "main" {
  name = var.domain
}

locals {
  # NW-02: the service name plus a per-site name used by the latency probe (FR-06).
  hostnames = {
    apex  = var.domain
    tokyo = "tokyo.${var.domain}"
  }
}

resource "aws_route53_record" "a" {
  for_each = local.hostnames
  zone_id  = data.aws_route53_zone.main.zone_id
  name     = each.value
  type     = "A"
  ttl      = 60
  records  = [aws_eip.app.public_ip]
}

resource "aws_route53_record" "aaaa" {
  for_each = local.hostnames
  zone_id  = data.aws_route53_zone.main.zone_id
  name     = each.value
  type     = "AAAA"
  ttl      = 60
  records  = aws_instance.app.ipv6_addresses
}
