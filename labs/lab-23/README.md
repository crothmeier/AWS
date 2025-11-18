# Lab 23: Cost Optimization Strategies

## Overview
Analyze your $2k/month homelab costs vs AWS, and learn strategies to optimize AWS spending.

**Homelab Equivalent**: Your monthly operational costs and TCO analysis

**Time**: 45 minutes | **Cost**: $0 (analysis only)

## Your Homelab TCO (Total Cost of Ownership)

### Capital Costs
```
4x GPU Servers (w/ RTX 3090)  : $8,000
25GbE Networking (switch)     : $2,000
ZFS Storage (20TB SSD)        : $3,000
UPS Systems                   : $1,000
Rack & Infrastructure         : $1,000
                         Total: $15,000
```

### Monthly Operational Costs
```
Electricity (~2.5kW 24/7)     : $180/mo
Internet (1Gbps fiber)        : $100/mo
Cooling/HVAC increase         : $50/mo
Maintenance/upgrades          : $50/mo
                         Total: $380/mo
```

### Amortized Monthly Cost (3-year lifespan)
```
Capital amortized             : $417/mo ($15k / 36 months)
Operational                   : $380/mo
                    **Total: ~$797/mo**
```

## AWS Equivalent Infrastructure Cost

### Always-On (24/7) Replication

| Component | Homelab | AWS Service | AWS Monthly Cost |
|-----------|---------|-------------|------------------|
| 4x GPU nodes | 4x RTX 3090 | 4x p3.2xlarge on-demand | $8,935 |
| K3s cluster | K3s 4-node | EKS + 4x t3.large nodes | $350 |
| ZFS 20TB | Local ZFS | 20TB EBS gp3 | $1,600 |
| NFS shares | Local NFS | 1TB EFS | $300 |
| 25GbE network | Physical | Enhanced networking | $0 |
| VPC networking | VLANs | VPC + 3 NAT Gateways | $109 |
| **Total** | **~$797/mo** | | **~$11,294/mo** |

**AWS is 14x more expensive for 24/7 GPU workloads!** ❌

### Optimized AWS Strategy

| Component | Strategy | AWS Monthly Cost |
|-----------|----------|------------------|
| 4x GPU nodes | p3.2xlarge **Spot** instances | ~$2,681 (70% savings) |
| K3s cluster | EKS + Spot node groups | $150 |
| ZFS 20TB | 20TB EBS gp3 + snapshots to S3 | $1,200 |
| NFS shares | EFS with lifecycle to IA | $150 |
| VPC networking | Single NAT Gateway | $36 |
| **Total** | | **~$4,217/mo** |

**Still 5.3x more than homelab** ❌

### Hybrid Strategy (RECOMMENDED)

| Component | Where to Run | Monthly Cost |
|-----------|--------------|--------------|
| **24/7 GPU training** | **Homelab** (primary) | $797 |
| Burst GPU capacity | AWS Spot (when needed) | ~$300/mo avg |
| K3s dev/test | Homelab | Included |
| K3s production | EKS (for HA) | $150 |
| Primary storage | Homelab ZFS | Included |
| Backup/DR | S3 Glacier (5TB) | $23 |
| Monitoring | CloudWatch + local | $20 |
| **Total** | | **~$1,290/mo** |

**This is your sweet spot**: Homelab + AWS for HA/DR/burst

## Cost Optimization Techniques

### 1. Compute Optimization

#### Use Spot Instances (60-90% savings)
```bash
# Launch spot instance with interruption handling
aws ec2 run-instances \
  --instance-type p3.2xlarge \
  --instance-market-options \
    'MarketType=spot,SpotOptions={SpotInstanceType=persistent,MaxPrice=1.50}'
```

**Best for**: Training jobs with checkpointing, batch processing

#### Reserved Instances (40-60% savings)
```bash
# Purchase 1-year RI (if committing to AWS)
aws ec2 purchase-reserved-instances-offering \
  --reserved-instances-offering-id xxx \
  --instance-count 1
```

**Best for**: Predictable, always-on workloads (but homelab is cheaper!)

#### Savings Plans (30-50% savings)
- Commit to $$$/hour for 1 or 3 years
- More flexible than RIs
- Applies across instance families

### 2. Storage Optimization

#### Use Appropriate EBS Types
| Your Use Case | Wrong Choice | Right Choice | Savings |
|---------------|--------------|--------------|---------|
| GPU training data | io2 (expensive IOPS) | gp3 (cheaper) | 70% |
| Infrequent access | EBS 24/7 | S3 Glacier | 90% |
| Temporary data | EBS (persistent) | Instance store (free) | 100% |

```bash
# Migrate infrequent access to S3
aws s3 sync /data s3://my-bucket --storage-class GLACIER_IR
```

#### EBS Snapshot Lifecycle
```bash
# Auto-delete snapshots older than 30 days
aws dlm create-lifecycle-policy \
  --policy-details file://snapshot-policy.json
```

### 3. Network Optimization

#### Use VPC Endpoints (save NAT costs)
```bash
# S3 endpoint (free)
aws ec2 create-vpc-endpoint \
  --vpc-id vpc-xxx \
  --service-name com.amazonaws.us-east-1.s3
```

**Savings**: Avoid NAT Gateway data charges ($0.045/GB)

#### Minimize Data Transfer
- Keep data in same region (free transfer within AZ)
- Use CloudFront for distribution (cheaper than EC2 egress)
- Compress before transfer

### 4. Right-Sizing

#### Identify Idle Resources
```bash
# Find instances with <10% CPU for 7 days
aws cloudwatch get-metric-statistics \
  --namespace AWS/EC2 \
  --metric-name CPUUtilization \
  --dimensions Name=InstanceId,Value=i-xxx \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-08T00:00:00Z \
  --period 3600 \
  --statistics Average
```

#### Auto-Scaling
```yaml
# EKS cluster autoscaler
apiVersion: autoscaling/v1
kind: HorizontalPodAutoscaler
metadata:
  name: gpu-workload
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: training-job
  minReplicas: 0  # Scale to zero when idle!
  maxReplicas: 10
```

### 5. Scheduling

#### Stop Resources During Off-Hours

```bash
# Lambda function to stop dev instances at 6 PM
import boto3
ec2 = boto3.client('ec2')

def lambda_handler(event, context):
    instances = ['i-xxx', 'i-yyy']
    ec2.stop_instances(InstanceIds=instances)
    return 'Stopped instances'
```

**Savings**: If dev environment runs 8hrs/day instead of 24hrs/day = 66% savings

### 6. Leverage Free Tier

| Service | Free Tier | How to Use |
|---------|-----------|------------|
| EC2 | 750 hrs/mo t2.micro (1 year) | Bastion host |
| EBS | 30 GB gp3 | OS disks |
| S3 | 5 GB storage | Config files |
| CloudWatch | 10 metrics | Basic monitoring |
| Data Transfer | 100 GB out/mo | Lab cleanup before limit |

## AWS Cost Tools

### 1. Cost Explorer

```bash
# Get month-to-date costs by service
aws ce get-cost-and-usage \
  --time-period Start=2024-01-01,End=2024-01-31 \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=SERVICE
```

### 2. Budgets and Alerts

```bash
# Create $100/mo budget
aws budgets create-budget \
  --account-id 123456789012 \
  --budget file://budget.json \
  --notifications-with-subscribers file://notifications.json
```

### 3. Trusted Advisor

Check for:
- Idle EC2 instances
- Unattached EBS volumes
- Unused Elastic IPs
- Reserved Instance optimization

```bash
# Get Trusted Advisor checks (requires Business/Enterprise support)
aws support describe-trusted-advisor-checks --language en
```

### 4. Cost Allocation Tags

```bash
# Tag all resources
aws ec2 create-tags \
  --resources i-xxx vol-yyy \
  --tags Key=Project,Value=ML-Training Key=CostCenter,Value=Research
```

Then track costs by tag in Cost Explorer.

## Homelab vs AWS Decision Matrix

| Scenario | Use Homelab | Use AWS |
|----------|-------------|---------|
| **24/7 GPU training** | ✅ Yes (14x cheaper) | ❌ No |
| **Burst GPU (need 8 GPUs for 1 week/mo)** | ❌ No (need to buy 4 more) | ✅ Yes (Spot) |
| **High availability >99.9%** | ❌ No (single location) | ✅ Yes (multi-AZ) |
| **Global distribution** | ❌ No | ✅ Yes |
| **Quick experiments** | ✅ Yes (you own it) | ✅ Yes (spin up/down) |
| **Long-term storage (100TB)** | ✅ Yes (~$3k ZFS) | ❌ No ($20k/mo) |
| **Disaster recovery** | ❌ No (single site) | ✅ Yes (backup target) |
| **Learning/certification** | ⚠️ Limited AWS experience | ✅ Yes (real AWS) |

## Recommended Strategy for Your Setup

### Phase 1: Keep Homelab Primary (Current)
- ✅ Run 24/7 GPU training in homelab
- ✅ Use AWS for SAA learning labs only
- ✅ Set strict AWS budget alerts ($200/mo)
- **Cost**: $797/mo homelab + $50/mo AWS labs = **$847/mo**

### Phase 2: Hybrid (When You Need HA)
- ✅ Homelab for GPU training (24/7)
- ✅ EKS for production K8s workloads (HA)
- ✅ S3/Glacier for backup (DR)
- ✅ AWS Spot for burst capacity
- **Cost**: $797 homelab + $300 AWS = **~$1,097/mo**

### Phase 3: Cloud-First (If Scaling Beyond Homelab)
- ⚠️ Only if business needs require
- Use Reserved Instances / Savings Plans
- Multi-region deployment
- **Cost**: ~$4,000-6,000/mo (still expensive!)

## Cost Tracking Template

```bash
# Monthly cost review script
#!/bin/bash

echo "=== AWS Cost Review ==="
echo ""
echo "This month (MTD):"
aws ce get-cost-and-usage \
  --time-period Start=$(date -d "$(date +%Y-%m-01)" +%Y-%m-%d),End=$(date +%Y-%m-%d) \
  --granularity MONTHLY \
  --metrics UnblendedCost

echo ""
echo "Top 5 services:"
aws ce get-cost-and-usage \
  --time-period Start=$(date -d "$(date +%Y-%m-01)" +%Y-%m-%d),End=$(date +%Y-%m-%d) \
  --granularity MONTHLY \
  --metrics UnblendedCost \
  --group-by Type=SERVICE \
  | jq '.ResultsByTime[0].Groups | sort_by(.Metrics.UnblendedCost.Amount) | reverse | .[0:5]'

echo ""
echo "Homelab equivalent cost: $797/mo"
echo "AWS should be < $300/mo for labs and DR"
```

## Key Takeaways

1. **Your homelab is cost-effective for 24/7 GPU workloads** (14x cheaper than AWS)
2. **Use AWS for**:
   - Learning/certification
   - HA production workloads (EKS)
   - Disaster recovery (S3 backups)
   - Burst capacity (Spot instances)
3. **Hybrid strategy**: ~$1,097/mo (homelab + selective AWS)
4. **Set budget alerts**: Prevent surprise bills
5. **Use Spot instances**: 70% savings for GPU burst workloads

## Cleanup

This lab is analysis-only (no resources to cleanup). Use the cost tracking scripts to monitor actual spending.

## Next Steps

- **Lab 21**: Set up Storage Gateway for homelab backup to S3
- **Lab 22**: Configure VPN for homelab-to-AWS connectivity
- **Lab 24**: Multi-region deployment (if expanding beyond homelab)
