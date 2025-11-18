# Lab 1: Multi-AZ VPC with Isolated Subnets

## Overview

Build a production-grade VPC with multiple availability zones, just like you segment your homelab with VLANs. This lab creates the foundation for all subsequent labs.

**Homelab Equivalent**: Your VLAN segmentation (management, storage, compute, guest networks)

**AWS Services**: VPC, Subnets, Route Tables, Internet Gateway, NAT Gateway

**Time**: 30-45 minutes

**Cost**: ~$0.045/hour (~$1.08/day)

## What You'll Build

```
VPC (10.0.0.0/16)
├── Availability Zone A (us-east-1a)
│   ├── Public Subnet (10.0.1.0/24)
│   ├── Private Subnet (10.0.10.0/24)
│   └── Database Subnet (10.0.20.0/24)
├── Availability Zone B (us-east-1b)
│   ├── Public Subnet (10.0.2.0/24)
│   ├── Private Subnet (10.0.11.0/24)
│   └── Database Subnet (10.0.21.0/24)
└── Availability Zone C (us-east-1c)
    ├── Public Subnet (10.0.3.0/24)
    ├── Private Subnet (10.0.12.0/24)
    └── Database Subnet (10.0.22.0/24)
```

## Homelab Comparison

| Homelab (Proxmox) | AWS VPC |
|------------------|---------|
| VLAN 10 - Management | Public Subnets |
| VLAN 20 - Compute | Private Subnets |
| VLAN 30 - Storage | Database Subnets |
| Router ACLs | Security Groups + NACLs |
| pfSense firewall | NAT Gateway + IGW |
| Single physical location | 3 Availability Zones |

**Key Difference**: In AWS, availability zones are physically separate data centers, providing much higher resilience than a single homelab location.

## Learning Objectives

- ✅ Understand VPC CIDR planning
- ✅ Configure multi-AZ architecture for high availability
- ✅ Implement public vs private subnet patterns
- ✅ Set up NAT Gateways for outbound internet access
- ✅ Create route tables and routing policies
- ✅ Apply network ACLs for subnet-level security

## Prerequisites

- AWS account with admin access
- AWS CLI configured (`aws configure`)
- Basic understanding of networking (CIDR, subnets, routing)

## Deployment Options

### Option 1: CloudFormation (Recommended for SAA exam)

```bash
# Validate template
aws cloudformation validate-template \
  --template-body file://cloudformation.yaml

# Deploy stack
aws cloudformation create-stack \
  --stack-name homelab-vpc-lab01 \
  --template-body file://cloudformation.yaml \
  --parameters ParameterKey=EnvironmentName,ParameterValue=homelab-dev

# Monitor progress
aws cloudformation wait stack-create-complete \
  --stack-name homelab-vpc-lab01

# Get outputs
aws cloudformation describe-stacks \
  --stack-name homelab-vpc-lab01 \
  --query 'Stacks[0].Outputs'
```

### Option 2: Terraform

```bash
cd terraform/

# Initialize
terraform init

# Plan
terraform plan -var="environment_name=homelab-dev"

# Apply
terraform apply -var="environment_name=homelab-dev" -auto-approve

# View outputs
terraform output
```

### Option 3: AWS Console

Follow the detailed [console-steps.md](./console-steps.md) guide.

## Post-Deployment Verification

```bash
# Get VPC ID
VPC_ID=$(aws cloudformation describe-stacks \
  --stack-name homelab-vpc-lab01 \
  --query 'Stacks[0].Outputs[?OutputKey==`VPCId`].OutputValue' \
  --output text)

# Verify VPC
aws ec2 describe-vpcs --vpc-ids $VPC_ID

# List all subnets
aws ec2 describe-subnets --filters "Name=vpc-id,Values=$VPC_ID" \
  --query 'Subnets[*].[SubnetId,AvailabilityZone,CidrBlock,Tags[?Key==`Name`].Value|[0]]' \
  --output table

# Check route tables
aws ec2 describe-route-tables --filters "Name=vpc-id,Values=$VPC_ID" \
  --output table

# Verify NAT Gateways are active
aws ec2 describe-nat-gateways --filter "Name=vpc-id,Values=$VPC_ID" \
  --query 'NatGateways[*].[NatGatewayId,State,SubnetId]' \
  --output table
```

## Testing the VPC

Deploy a test EC2 instance in the private subnet to verify NAT Gateway connectivity:

```bash
# Launch test instance in private subnet
PRIVATE_SUBNET=$(aws cloudformation describe-stacks \
  --stack-name homelab-vpc-lab01 \
  --query 'Stacks[0].Outputs[?OutputKey==`PrivateSubnet1`].OutputValue' \
  --output text)

aws ec2 run-instances \
  --image-id ami-0c55b159cbfafe1f0 \
  --instance-type t3.micro \
  --subnet-id $PRIVATE_SUBNET \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=vpc-test}]'
```

## Key Concepts

### 1. CIDR Planning
- VPC: /16 = 65,536 IPs
- Subnets: /24 = 256 IPs each
- Leave room for growth (we're only using 9 of 256 possible /24 subnets)

### 2. Public vs Private Subnets
- **Public**: Has route to Internet Gateway (0.0.0.0/0 → IGW)
- **Private**: Routes internet traffic through NAT Gateway

### 3. NAT Gateway Costs
- $0.045/hour per NAT Gateway
- $0.045/GB processed
- We deploy one per AZ for HA (3 total = $0.135/hour)
- **Cost savings option**: Use single NAT Gateway in production-light scenarios

### 4. Availability Zones
- AWS: Physically separate data centers within a region
- Your homelab: Single location
- Best practice: Spread resources across 3 AZs

## SAA Exam Tips

- Know the difference between **Security Groups** (stateful) and **NACLs** (stateless)
- Understand when to use **NAT Gateway** (AWS-managed, HA) vs **NAT Instance** (self-managed, cheaper)
- Remember: One **Internet Gateway** per VPC, multiple **NAT Gateways** for HA
- VPC Flow Logs can be sent to CloudWatch or S3 for analysis
- VPC peering is NOT transitive (important for exam questions)

## Cost Breakdown

See [cost-estimate.md](./cost-estimate.md) for detailed pricing.

**TL;DR**: $32.40/month if running 24/7, effectively zero if deleted after lab.

## Cleanup

```bash
# Delete CloudFormation stack
aws cloudformation delete-stack --stack-name homelab-vpc-lab01
aws cloudformation wait stack-delete-complete --stack-name homelab-vpc-lab01

# Or use cleanup script
./cleanup.sh

# For Terraform
cd terraform/
terraform destroy -var="environment_name=homelab-dev" -auto-approve
```

**Important**: NAT Gateways take 5-10 minutes to delete. Be patient!

## Troubleshooting

### Issue: Stack creation fails at NAT Gateway

**Cause**: EIP limit reached (default 5 per region)

**Solution**: Request limit increase or delete unused EIPs

```bash
# Check EIP usage
aws ec2 describe-addresses
```

### Issue: Can't reach internet from private subnet

**Cause**: Missing route to NAT Gateway

**Solution**: Verify route table

```bash
aws ec2 describe-route-tables --filters "Name=vpc-id,Values=$VPC_ID"
```

## Next Steps

- **Lab 2**: VPC Peering and Transit Gateway
- **Lab 6**: Deploy EKS cluster in this VPC
- **Lab 11**: Add EBS volumes in private subnets

## Additional Resources

- [AWS VPC Documentation](https://docs.aws.amazon.com/vpc/)
- [VPC Sizing Calculator](https://www.davidc.net/sites/default/subnets/subnets.html)
- [AWS Well-Architected Framework - VPC Design](https://wa.aws.amazon.com/wat.pillar.reliability.en.html)

## Homelab Migration Notes

When migrating your homelab workloads to AWS:

1. **Map your VLANs to subnets**:
   - Management VLAN → Public subnets (for bastion hosts)
   - Compute VLAN → Private subnets (for workloads)
   - Storage VLAN → Database subnets (for RDS, EFS mounts)

2. **Security groups vs VLAN ACLs**:
   - Replace firewall rules with security groups
   - Use NACLs sparingly (only for subnet-level blocks)

3. **Routing**:
   - Your router → AWS Route Tables
   - Your pfSense rules → Security Group rules

4. **IP addressing**:
   - If using 192.168.x.x at home, pick different CIDR for AWS (e.g., 10.0.0.0/16)
   - Avoids conflicts when setting up VPN/Direct Connect (Lab 22)
