output "subnets" {
  value       = aws_subnet.subnets_new
  description = "Subnets Created"
}

output "subnets_rtables" {
  value       = aws_route_table.subnet_rtables
  description = "Subnets Route Tables"
}

output "subnets_natgw" {
  value       = aws_nat_gateway.subnet_natgw
  description = "Subnets Route Tables"
}