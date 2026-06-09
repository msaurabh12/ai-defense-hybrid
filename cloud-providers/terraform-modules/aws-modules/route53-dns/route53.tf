resource "aws_route53_zone" "dns_private" {
  count = var.existing_dns_zone == null ? 1 : 0
  name  = var.dns_domain

  vpc {
    vpc_id = var.dns_vpc
  }
}

resource "aws_route53_record" "dns_record" {
  count   = length(var.dns_record_ips)
  zone_id = var.existing_dns_zone == null ? aws_route53_zone.dns_private[0].zone_id : var.existing_dns_zone
  name    = "${var.dns_record_hostnames[count.index]}.${var.dns_domain}"
  type    = "A"
  ttl     = 300
  records = [var.dns_record_ips[count.index]]
}