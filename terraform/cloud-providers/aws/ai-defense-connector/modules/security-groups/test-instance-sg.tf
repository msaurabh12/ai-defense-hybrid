##################################################################################################################################
# Security Group for Test Instances
##################################################################################################################################

resource "aws_security_group" "sg" {
  name   = var.sg_name
  vpc_id = var.sg_vpc.id

  tags = merge(
    { Name = "${var.sg_name}" },
    var.tags,
    var.module_tags
  )
}

resource "aws_vpc_security_group_ingress_rule" "sg_ingress_rules" {
  count             = length(var.sg_ingress_rules)
  security_group_id = aws_security_group.sg.id

  from_port   = var.sg_ingress_rules[count.index]["from_port"]
  to_port     = var.sg_ingress_rules[count.index]["to_port"]
  ip_protocol = var.sg_ingress_rules[count.index]["protocol"]
  cidr_ipv4   = var.sg_ingress_rules[count.index]["cidr_blocks"][0]
  description = var.sg_ingress_rules[count.index]["description"]
}

resource "aws_vpc_security_group_egress_rule" "sg_egress_rules" {
  count             = length(var.sg_egress_rules)
  security_group_id = aws_security_group.sg.id

  from_port   = var.sg_egress_rules[count.index]["from_port"]
  to_port     = var.sg_egress_rules[count.index]["to_port"]
  ip_protocol = var.sg_egress_rules[count.index]["protocol"]
  cidr_ipv4   = var.sg_egress_rules[count.index]["cidr_blocks"][0]
  description = var.sg_egress_rules[count.index]["description"]
}

