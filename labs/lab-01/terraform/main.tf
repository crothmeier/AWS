# Lab 1: Multi-AZ VPC - Terraform Implementation
# Homelab equivalent: VLAN-segmented network with pfSense

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "AWS-SAA-Labs"
      Lab         = "01-Multi-AZ-VPC"
      Environment = var.environment_name
      ManagedBy   = "Terraform"
      HomelabUser = "crothmeier"
    }
  }
}

# Data source for availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name              = "${var.environment_name}-vpc"
    HomelabEquivalent = "Physical network infrastructure"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name              = "${var.environment_name}-igw"
    HomelabEquivalent = "Router WAN / pfSense"
  }
}

# Public Subnets (Management VLAN equivalent)
resource "aws_subnet" "public" {
  count                   = 3
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, count.index + 1)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name              = "${var.environment_name}-public-subnet-az${count.index + 1}"
    Type              = "Public"
    HomelabEquivalent = count.index == 0 ? "VLAN 10 - Management" : ""
  }
}

# Private Subnets (Compute VLAN equivalent)
resource "aws_subnet" "private" {
  count             = 3
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + 10)
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name              = "${var.environment_name}-private-subnet-az${count.index + 1}"
    Type              = "Private"
    HomelabEquivalent = count.index == 0 ? "VLAN 20 - Compute/K3s" : ""
  }
}

# Database Subnets (Storage VLAN equivalent)
resource "aws_subnet" "database" {
  count             = 3
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + 20)
  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name              = "${var.environment_name}-database-subnet-az${count.index + 1}"
    Type              = "Database"
    HomelabEquivalent = count.index == 0 ? "VLAN 30 - Storage/NFS" : ""
  }
}

# Elastic IPs for NAT Gateways
resource "aws_eip" "nat" {
  count  = var.enable_nat_gateway_ha ? 3 : 1
  domain = "vpc"

  tags = {
    Name = "${var.environment_name}-nat-eip-az${count.index + 1}"
  }

  depends_on = [aws_internet_gateway.main]
}

# NAT Gateways
resource "aws_nat_gateway" "main" {
  count         = var.enable_nat_gateway_ha ? 3 : 1
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id

  tags = {
    Name              = "${var.environment_name}-nat-gw-az${count.index + 1}"
    HomelabEquivalent = "pfSense NAT / Router NAT"
  }

  depends_on = [aws_internet_gateway.main]
}

# Public Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.environment_name}-public-routes"
  }
}

resource "aws_route" "public_internet_gateway" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table_association" "public" {
  count          = 3
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# Private Route Tables (one per AZ)
resource "aws_route_table" "private" {
  count  = 3
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.environment_name}-private-routes-az${count.index + 1}"
  }
}

resource "aws_route" "private_nat_gateway" {
  count                  = 3
  route_table_id         = aws_route_table.private[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = var.enable_nat_gateway_ha ? aws_nat_gateway.main[count.index].id : aws_nat_gateway.main[0].id
}

resource "aws_route_table_association" "private" {
  count          = 3
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

resource "aws_route_table_association" "database" {
  count          = 3
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

# VPC Flow Logs (like tcpdump/Wireshark)
resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/aws/vpc/${var.environment_name}"
  retention_in_days = 7

  tags = {
    Name              = "${var.environment_name}-vpc-flow-logs"
    HomelabEquivalent = "tcpdump / Wireshark captures"
  }
}

resource "aws_iam_role" "vpc_flow_logs" {
  name = "${var.environment_name}-vpc-flow-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "vpc_flow_logs" {
  name = "${var.environment_name}-vpc-flow-logs-policy"
  role = aws_iam_role.vpc_flow_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_flow_log" "main" {
  vpc_id                   = aws_vpc.main.id
  traffic_type             = "ALL"
  log_destination_type     = "cloud-watch-logs"
  log_destination          = aws_cloudwatch_log_group.vpc_flow_logs.arn
  iam_role_arn             = aws_iam_role.vpc_flow_logs.arn

  tags = {
    Name = "${var.environment_name}-vpc-flow-log"
  }
}
