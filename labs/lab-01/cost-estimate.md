# Lab 1: Cost Estimate - Multi-AZ VPC

## Monthly Cost Breakdown (HA Configuration)

| Service | Quantity | Unit Cost | Monthly Cost |
|---------|----------|-----------|--------------|
| NAT Gateway (hours) | 3 gateways × 730 hrs | $0.045/hr | $98.55 |
| NAT Gateway (data) | ~200 GB processed | $0.045/GB | $9.00 |
| VPC Flow Logs (storage) | ~5 GB/day | ~$0.03/GB | $1.00 |
| Elastic IPs | 3 (attached) | $0.00 | $0.00 |
| **Total** | | | **~$108.55/mo** |

## Monthly Cost Breakdown (Single NAT Configuration)

Set `EnableNATGatewayHA=false` in CloudFormation or `enable_nat_gateway_ha=false` in Terraform:

| Service | Quantity | Unit Cost | Monthly Cost |
|---------|----------|-----------|--------------|
| NAT Gateway (hours) | 1 gateway × 730 hrs | $0.045/hr | $32.85 |
| NAT Gateway (data) | ~50 GB processed | $0.045/GB | $2.25 |
| VPC Flow Logs (storage) | ~5 GB/day | ~$0.03/GB | $1.00 |
| Elastic IPs | 1 (attached) | $0.00 | $0.00 |
| **Total** | | | **~$36.10/mo** |

## Lab Duration Cost

If you complete this lab and **delete resources within 1 hour**:

| Configuration | Hourly Cost | Lab Cost |
|---------------|-------------|----------|
| HA (3 NAT Gateways) | $0.135 | $0.14 |
| Single NAT Gateway | $0.045 | $0.05 |

## Homelab Comparison

### Your Current Setup
- **Capital Cost**: ~$15,000 (servers, networking, UPS)
- **Monthly Operational**:
  - Electricity: ~$150/mo (4 GPU nodes @ 300W each + networking)
  - Internet: $100/mo (1Gbps fiber)
  - Cooling/HVAC increase: ~$50/mo
  - **Total**: ~$300/mo + depreciation (~$400/mo over 3 years)
  - **Effective Monthly**: ~$700/mo

### AWS Equivalent Network Infrastructure
- **Capital Cost**: $0
- **Monthly Operational**: $36-109/mo (just for networking layer)
- **Flexibility**: Scale up/down instantly
- **Availability**: 99.99% SLA vs single location

## Cost Optimization Strategies

### 1. Single NAT Gateway (70% savings)
```bash
# CloudFormation
aws cloudformation create-stack \
  --stack-name homelab-vpc-lab01 \
  --template-body file://cloudformation.yaml \
  --parameters ParameterKey=EnableNATGatewayHA,ParameterValue=false

# Terraform
terraform apply -var="enable_nat_gateway_ha=false"
```
**Savings**: $72.45/mo
**Trade-off**: Single point of failure (acceptable for dev/test)

### 2. VPC Endpoints for AWS Services
Instead of NAT Gateway traffic to S3/DynamoDB, use VPC endpoints (free):

```bash
# S3 Gateway Endpoint (no charge)
aws ec2 create-vpc-endpoint \
  --vpc-id vpc-xxx \
  --service-name com.amazonaws.us-east-1.s3 \
  --route-table-ids rtb-xxx

# DynamoDB Gateway Endpoint (no charge)
aws ec2 create-vpc-endpoint \
  --vpc-id vpc-xxx \
  --service-name com.amazonaws.us-east-1.dynamodb \
  --route-table-ids rtb-xxx
```
**Savings**: Reduces NAT Gateway data processing charges by ~30-50%

### 3. Turn Off During Non-Use
For labs and development:

```bash
# Delete stack when not in use
./cleanup.sh

# Recreate when needed (< 5 minutes)
aws cloudformation create-stack ...
```
**Savings**: Pay only when actively learning (~$0.05-0.14/hour)

### 4. Use AWS Free Tier Eligible Resources
This VPC infrastructure itself is free. Costs come from:
- NAT Gateways (NOT free tier eligible)
- VPC Flow Logs data ingestion (free tier: 5GB)
- Data transfer out (free tier: 100GB/mo)

## Regional Pricing Differences

| Region | NAT Gateway/hour | Data Processing/GB |
|--------|------------------|--------------------|
| us-east-1 (N. Virginia) | $0.045 | $0.045 |
| us-west-2 (Oregon) | $0.045 | $0.045 |
| eu-west-1 (Ireland) | $0.048 | $0.048 |
| ap-southeast-1 (Singapore) | $0.059 | $0.059 |

**Recommendation**: Use **us-east-1** for lab exercises (lowest cost, most services available)

## What's NOT Included in This Estimate

These costs are ONLY for the VPC infrastructure. Not included:
- EC2 instances (covered in subsequent labs)
- EBS volumes (Lab 11-13)
- Load balancers (Lab 5)
- Direct Connect (Lab 22): $0.30/hour port + data transfer
- VPN connections: $0.05/hour per connection

## Comparison: Running Full Homelab in AWS

To replicate your entire setup:

| Your Homelab | AWS Equivalent | Monthly Cost |
|--------------|----------------|--------------|
| 4x GPU nodes (RTX 3090) | 4x p3.2xlarge (spot) | ~$800/mo |
| ZFS 20TB storage | 20TB EBS gp3 | ~$1,600/mo |
| 25GbE networking | Enhanced networking | Included |
| K3s cluster | EKS cluster | $73/mo |
| NFS shares | EFS (1TB) | ~$300/mo |
| Networking (this lab) | VPC + NAT | ~$109/mo |
| **Total** | | **~$2,882/mo** |

**Your homelab**: ~$700/mo (operational + amortized capital)

**Breakeven**: AWS makes sense when:
- Need multi-region/global distribution
- High availability > 99.9% required
- Workloads are bursty (not 24/7)
- Using spot instances heavily
- Don't want hardware management

For your always-on GPU workloads, homelab is more cost-effective!

## Billing Alerts Setup

**CRITICAL**: Set up billing alerts before deploying:

```bash
# Create SNS topic for billing alerts
aws sns create-topic --name billing-alerts

# Subscribe your email
aws sns subscribe \
  --topic-arn arn:aws:sns:us-east-1:ACCOUNT_ID:billing-alerts \
  --protocol email \
  --notification-endpoint your-email@example.com

# Create CloudWatch alarm
aws cloudwatch put-metric-alarm \
  --alarm-name "Billing-Alert-50USD" \
  --alarm-description "Alert when charges exceed $50" \
  --metric-name EstimatedCharges \
  --namespace AWS/Billing \
  --statistic Maximum \
  --period 21600 \
  --threshold 50 \
  --comparison-operator GreaterThanThreshold \
  --evaluation-periods 1 \
  --alarm-actions arn:aws:sns:us-east-1:ACCOUNT_ID:billing-alerts
```

## Cost Tracking During Labs

Use AWS Cost Explorer to track spending:

```bash
# Get month-to-date costs
aws ce get-cost-and-usage \
  --time-period Start=2024-01-01,End=2024-01-31 \
  --granularity MONTHLY \
  --metrics BlendedCost \
  --group-by Type=SERVICE
```

## Summary

- **Lab duration cost**: $0.05 - $0.14 (complete and cleanup within 1 hour)
- **Full month HA**: ~$108.55/mo
- **Full month single NAT**: ~$36.10/mo
- **Homelab equivalent**: ~$700/mo (but you own the hardware)

**Bottom Line**: VPC networking is relatively cheap. The big costs come from compute (GPU instances) and storage.
