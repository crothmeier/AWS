# AWS SAA Labs - Quick Start Guide

## For Homelab Users (Like You!)

You run a 4-GPU homelab with K3s, ZFS, and 25GbE networking. This guide helps you translate that to AWS.

## 🚀 5-Minute Setup

### 1. Prerequisites

```bash
# Check AWS CLI
aws --version
# Should show version 2.x

# Configure credentials
aws configure
# Enter: Access Key, Secret Key, Region (us-east-1), Output (json)

# Verify
aws sts get-caller-identity
```

### 2. Set Billing Alert (CRITICAL!)

```bash
# Create $100/month budget alert
cd cost-calculator/
./setup-alerts.sh
```

### 3. Run Cost Comparison

```bash
# See how your $797/mo homelab compares to AWS
python3 cost-calculator/calculator.py --all
```

Expected output:
```
Homelab (yours):        $797/mo      ← Most cost-effective for 24/7
AWS on-demand 24/7:     $11,294/mo   ← 14x more expensive!
AWS spot 24/7:          $4,217/mo    ← Still 5.3x more
Hybrid strategy:        $1,290/mo    ← Best of both worlds
```

**Key insight**: Keep your homelab for 24/7 GPU work!

## 🎯 First Lab: VPC (30 minutes)

Your homelab VLANs → AWS VPC subnets

```bash
cd labs/lab-01/

# Option A: CloudFormation (recommended for SAA exam)
aws cloudformation create-stack \
  --stack-name my-first-vpc \
  --template-body file://cloudformation.yaml

# Option B: Terraform (if you prefer)
cd terraform/
terraform init
terraform apply

# Verify
aws ec2 describe-vpcs --filters "Name=tag:Name,Values=homelab-dev-vpc"

# CLEANUP (important!)
cd ..
./cleanup.sh
```

**Cost**: ~$0.05 for 30-minute lab, ~$109/mo if you forget to delete!

## 🎓 Learning Paths

### Path 1: Just Want SAA Certification
1. Lab 01 (VPC) - 30 min
2. Lab 06 (EKS) - 60 min
3. Lab 11 (EBS) - 30 min
4. Lab 23 (Cost) - 45 min
5. Continue through remaining labs

**Total time**: ~15-20 hours
**Total cost**: $20-50 if you cleanup properly

### Path 2: Considering Migrating Homelab to AWS
1. Lab 23 (Cost analysis) - **READ THIS FIRST!**
2. Lab 01 (VPC) - Network foundation
3. Lab 16 (GPU instances) - Your primary workload
4. Lab 06 (EKS) - K3s equivalent
5. Lab 21 (Storage Gateway) - Homelab backup

**Spoiler**: Don't migrate! Use hybrid approach instead.

### Path 3: Just Experimenting
1. Run cost calculator: `python3 cost-calculator/calculator.py --all`
2. Try Lab 16 (GPU) for 1 hour: ~$3
3. Read Lab 23 (Cost optimization)
4. Decide if AWS makes sense for your use case

## 💰 Cost Management Rules

### RULE #1: Always Cleanup!
```bash
# After EVERY lab
cd labs/lab-XX/
./cleanup.sh

# Double-check
aws cloudformation list-stacks --stack-status-filter CREATE_COMPLETE
aws ec2 describe-instances --filters "Name=instance-state-name,Values=running"
```

### RULE #2: Set Budget Alerts
```bash
# Before deploying anything
cd cost-calculator/
./setup-alerts.sh
```

### RULE #3: Know Before You Deploy
```bash
# Check lab cost FIRST
python3 cost-calculator/calculator.py --lab 16

# For GPU labs, always use spot
aws ec2 run-instances --instance-market-options 'MarketType=spot'
```

### RULE #4: Use Spot for GPU
```bash
# Never run p3 instances on-demand for learning!
# p3.2xlarge: $3.06/hr on-demand vs $0.92/hr spot (70% savings)
```

## 📊 Your Homelab vs AWS Cheat Sheet

| You Have | AWS Equivalent | Use AWS When |
|----------|----------------|--------------|
| 4x RTX 3090 GPUs | p3.2xlarge (x4) | Need >4 GPUs temporarily |
| K3s cluster | Amazon EKS | Need HA across regions |
| ZFS storage | EBS + snapshots | Need managed backups |
| NFS server | Amazon EFS | Need scalable file storage |
| 25GbE network | Enhanced networking | Testing AWS networking |
| Proxmox VMs | EC2 instances | Need quick scaling |

**When to use homelab**: 24/7 GPU workloads (14x cheaper)
**When to use AWS**: HA, burst capacity, DR, learning

## 🔥 Common Pitfalls

### ❌ DON'T: Leave GPU instances running
```bash
# This costs $3.06/hour = $2,234/month!
aws ec2 run-instances --instance-type p3.2xlarge
# ... and forget about it
```

### ✅ DO: Use spot + cleanup
```bash
# This costs $0.92/hour, and you terminate after use
aws ec2 run-instances \
  --instance-type p3.2xlarge \
  --instance-market-options 'MarketType=spot'
# ... use it ... then:
aws ec2 terminate-instances --instance-ids i-xxx
```

### ❌ DON'T: Deploy to production
These are learning labs! Use separate AWS account for production.

### ✅ DO: Use a separate AWS account for labs
Keeps costs isolated and prevents accidental production impact.

### ❌ DON'T: Try to replicate entire homelab 24/7
At $11,294/mo, it's not cost-effective!

### ✅ DO: Use hybrid strategy
Homelab for 24/7 GPU, AWS for HA/DR/burst: ~$1,290/mo

## 📚 Lab Completion Checklist

For each lab:
- [ ] Read README.md
- [ ] Check cost-estimate.md
- [ ] Review homelab-comparison.md
- [ ] Deploy (CloudFormation or Terraform)
- [ ] Complete lab exercises
- [ ] Verify resources created
- [ ] **RUN CLEANUP SCRIPT**
- [ ] Verify resources deleted
- [ ] Check AWS billing dashboard

## 🆘 Troubleshooting

### "Stack creation failed"
```bash
# Check error
aws cloudformation describe-stack-events --stack-name STACK_NAME

# Common causes:
# - Region doesn't support instance type (use us-east-1)
# - Insufficient permissions (need admin for labs)
# - Resource limits (increase EIP limit if needed)
```

### "terraform apply fails"
```bash
# Initialize first
terraform init

# Check AWS credentials
aws sts get-caller-identity

# Use explicit region
terraform apply -var="aws_region=us-east-1"
```

### "I'm getting charged!"
```bash
# List all running resources
aws ec2 describe-instances --filters "Name=instance-state-name,Values=running"
aws cloudformation list-stacks --stack-status-filter CREATE_COMPLETE
aws eks list-clusters

# Nuclear option: delete everything
for stack in $(aws cloudformation list-stacks --stack-status-filter CREATE_COMPLETE --query 'StackSummaries[*].StackName' --output text); do
  aws cloudformation delete-stack --stack-name $stack
done
```

## 📱 Daily Workflow

### Morning (Before Lab)
```bash
# 1. Check current AWS costs
python3 cost-calculator/calculator.py --all

# 2. Pick a lab
cd labs/lab-XX/
cat README.md

# 3. Check cost
cat cost-estimate.md
```

### During Lab
```bash
# 1. Deploy
terraform apply
# or
aws cloudformation create-stack ...

# 2. Learn and experiment

# 3. Document findings
```

### Evening (After Lab)
```bash
# 1. CLEANUP
./cleanup.sh

# 2. Verify deletion
aws cloudformation list-stacks

# 3. Check spending
aws ce get-cost-and-usage ...
```

## 🎯 30-Day Learning Plan

| Week | Focus | Labs | Expected Cost |
|------|-------|------|---------------|
| 1 | Networking | 1-5 | $5-10 |
| 2 | Kubernetes | 6-10 | $10-20 |
| 3 | Storage | 11-15 | $5-15 |
| 4 | GPU & Cost | 16, 19, 23 | $10-20 |

**Total 30-day cost**: $30-65 (if you cleanup properly)

## 🚀 Ready to Start?

```bash
# 1. Set budget alert
cd cost-calculator/ && ./setup-alerts.sh

# 2. Run cost comparison
python3 calculator.py --all

# 3. Start Lab 1
cd ../labs/lab-01/
cat README.md

# 4. Deploy
terraform init && terraform apply

# 5. Learn!

# 6. Cleanup
./cleanup.sh

# 7. Verify
aws cloudformation list-stacks
```

## 🏆 Success Criteria

You'll know you're successful when you can:
- ✅ Deploy VPC matching your homelab VLANs
- ✅ Run EKS cluster (AWS version of your K3s)
- ✅ Launch GPU instances (AWS version of your RTX 3090s)
- ✅ Understand when AWS makes sense vs homelab
- ✅ Pass AWS SAA-C03 exam
- ✅ Keep AWS costs under $100/mo for labs

## 📞 Help & Resources

- **This repo**: Complete examples in labs 01, 06, 16, 23
- **AWS Docs**: https://docs.aws.amazon.com/
- **Cost Calculator**: https://calculator.aws/
- **SAA Exam Guide**: https://aws.amazon.com/certification/
- **Your homelab**: Best place to run 24/7 GPU workloads!

---

**Remember**: Your homelab is your secret weapon. Use AWS to complement it, not replace it!

**Good luck with your AWS certification!** 🎉
