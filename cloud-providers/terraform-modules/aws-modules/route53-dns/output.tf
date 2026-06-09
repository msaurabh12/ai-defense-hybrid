output "dns_private_zone" {
  value       = var.existing_dns_zone == null ? aws_route53_zone.dns_private[0] : var.existing_dns_zone
  description = "Private DNS Zone"
}

output "dns_record" {
  value       = aws_route53_record.dns_record
  description = "DNS Record"
}