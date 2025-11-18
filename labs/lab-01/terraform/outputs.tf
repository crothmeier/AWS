output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "database_subnet_ids" {
  description = "Database subnet IDs"
  value       = aws_subnet.database[*].id
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs"
  value       = aws_nat_gateway.main[*].id
}

output "nat_gateway_ips" {
  description = "NAT Gateway public IPs"
  value       = aws_eip.nat[*].public_ip
}

output "availability_zones" {
  description = "Availability zones used"
  value       = data.aws_availability_zones.available.names
}

output "homelab_comparison" {
  description = "How this maps to your homelab"
  value = {
    vpc               = "Your physical network infrastructure"
    public_subnets    = "VLAN 10 - Management network"
    private_subnets   = "VLAN 20 - Compute network (K3s nodes)"
    database_subnets  = "VLAN 30 - Storage network (NFS/ZFS)"
    internet_gateway  = "Your router's WAN port / pfSense"
    nat_gateways      = "pfSense NAT rules"
    route_tables      = "Your router's routing table"
    flow_logs         = "tcpdump / Wireshark packet captures"
  }
}

output "cost_estimate_monthly" {
  description = "Estimated monthly cost (USD)"
  value = var.enable_nat_gateway_ha ? {
    nat_gateways         = "$97.20 (3x NAT @ $32.40/mo each)"
    data_processing      = "~$9.00 (200GB @ $0.045/GB)"
    flow_logs            = "~$1.00"
    total                = "~$107.20/mo"
    homelab_comparison   = "Your homelab: ~$2000/mo (capital + operational)"
  } : {
    nat_gateways         = "$32.40 (1x NAT)"
    data_processing      = "~$3.00 (50GB @ $0.045/GB)"
    flow_logs            = "~$1.00"
    total                = "~$36.40/mo"
    homelab_comparison   = "Your homelab: ~$2000/mo (capital + operational)"
  }
}
