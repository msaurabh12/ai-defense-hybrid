#################################################################
# Cisco AI Defense Hybrid Connector - AWS Route 53 Private DNS
#################################################################

# Create new private hosted zone (when NOT using existing)
resource "aws_route53_zone" "main" {
  count = var.use_existing_dns_zone ? 0 : 1

  name = var.dns_zone_name

  vpc {
    vpc_id = module.vpc.vpc.id
  }

  tags = var.tags
}

# Lookup existing private hosted zone
data "aws_route53_zone" "existing" {
  count = var.use_existing_dns_zone ? 1 : 0

  name         = var.dns_zone_name
  private_zone = true
}

locals {
  dns_zone_id = var.use_existing_dns_zone ? data.aws_route53_zone.existing[0].zone_id : aws_route53_zone.main[0].zone_id
}

# A-record: <dns_record_name>.<dns_zone_name> -> <ingress_ip>
resource "aws_route53_record" "main" {
  zone_id = local.dns_zone_id
  name    = "${var.dns_record_name}.${var.dns_zone_name}"
  type    = "A"
  ttl     = var.dns_record_ttl
  records = [var.ingress_ip]
}

# Associate existing zone with new VPC when using existing zone but new VPC
resource "aws_route53_zone_association" "existing_zone_new_vpc" {
  count = var.use_existing_dns_zone && !var.use_existing_network ? 1 : 0

  zone_id = data.aws_route53_zone.existing[0].zone_id
  vpc_id  = module.vpc.vpc.id
}
