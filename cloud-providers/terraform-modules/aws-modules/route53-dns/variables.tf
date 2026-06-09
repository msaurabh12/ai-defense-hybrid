variable "dns_vpc" {
  description = "VPC associated with DNS zone"
}

variable "dns_domain" {
  description = "ISE Management Subnet"
  default     = "test-aws-ise.local"
}

variable "dns_record_hostnames" {
  type        = list(string)
  description = "List ISEv MGMT IPs to be entered into DNS "
  default     = []
}

variable "dns_record_ips" {
  #type    = list(string)
  description = "List ISEv MGMT IPs to be entered into DNS "
  default     = []
}

variable "existing_dns_zone" {
  description = "Existing DNS zone object to be passed to DNS module. DNS record will be created in this zone if object is provided"
  default     = null
}