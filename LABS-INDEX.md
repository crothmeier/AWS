# Complete Labs Index

## How to Use This Repository

1. **Start with Lab 1** - Foundation VPC (fully complete)
2. **Review Lab 6** - EKS basics (complete example)
3. **Check Lab 16** - GPU instances (complete, your sweet spot!)
4. **Study Lab 23** - Cost optimization (critical for your use case)
5. **Use remaining labs as templates** - Expand based on needs

## Lab Completion Status

| Lab | Title | Status | Priority |
|-----|-------|--------|----------|
| 01 | Multi-AZ VPC | ✅ Complete | HIGH - Start here |
| 02 | VPC Peering/TGW | 📝 Template | MEDIUM |
| 03 | Site-to-Site VPN | 📝 Template | MEDIUM |
| 04 | Enhanced Networking | 📝 Template | MEDIUM |
| 05 | Network Load Balancer | 📝 Template | MEDIUM |
| 06 | EKS Cluster Basics | ✅ Complete | HIGH - K3s equivalent |
| 07 | EKS Node Groups | 📝 Template | MEDIUM |
| 08 | EKS Fargate | 📝 Template | LOW |
| 09 | EKS App Mesh | 📝 Template | LOW |
| 10 | EKS CI/CD | 📝 Template | MEDIUM |
| 11 | EBS Volumes | 📝 Template | MEDIUM |
| 12 | EBS Snapshots | 📝 Template | MEDIUM |
| 13 | EBS RAID/Multi-Attach | 📝 Template | LOW |
| 14 | EFS Storage | 📝 Template | MEDIUM |
| 15 | FSx Lustre | 📝 Template | MEDIUM |
| 16 | P3 GPU Instances | ✅ Complete | **CRITICAL** - Your workload |
| 17 | EKS GPU Nodes | 📝 Template | HIGH |
| 18 | Auto Scaling | 📝 Template | MEDIUM |
| 19 | Spot Fleet GPU | 📝 Template | HIGH - Cost savings |
| 20 | Elastic Inference | 📝 Template | MEDIUM |
| 21 | Storage Gateway | 📝 Template | HIGH - Homelab backup |
| 22 | Direct Connect | 📝 Template | MEDIUM |
| 23 | Cost Optimization | ✅ Complete | **CRITICAL** - Read this! |
| 24 | Multi-Region Deploy | 📝 Template | LOW |
| 25 | Monitoring | 📝 Template | MEDIUM |

## Legend
- ✅ Complete: Full README, CloudFormation, Terraform, cost analysis, homelab comparison
- 📝 Template: Starter files, expand based on complete labs

## Quick Start Paths

### Path 1: SAA Exam Preparation (Recommended Order)
1. Lab 01 - VPC (foundation)
2. Lab 02 - VPC Peering
3. Lab 05 - Load Balancers
4. Lab 06 - EKS
5. Lab 11 - EBS
6. Lab 14 - EFS
7. Lab 23 - Cost Optimization
8. Continue through remaining labs

### Path 2: Homelab User (Your Scenario)
1. Lab 01 - VPC (understand networking)
2. Lab 06 - EKS (K3s equivalent)
3. Lab 16 - GPU instances (your primary workload)
4. Lab 23 - Cost optimization (critical!)
5. Lab 19 - Spot instances (reduce GPU costs)
6. Lab 21 - Storage Gateway (homelab backup)
7. Lab 22 - Direct Connect (hybrid connectivity)

### Path 3: Quick AWS Familiarization
1. Lab 01 - VPC (30 mins)
2. Lab 16 - GPU instances (40 mins)
3. Lab 23 - Cost analysis (45 mins)
4. Run cost calculator: `python3 cost-calculator/calculator.py --all`

## Lab Components

Each lab directory contains:
- `README.md` - Lab instructions and objectives
- `cloudformation.yaml` - CloudFormation template
- `terraform/` - Terraform implementation
- `cost-estimate.md` - Detailed pricing
- `cleanup.sh` - Resource cleanup script
- `homelab-comparison.md` - Your homelab mapping

## Cost Management

**CRITICAL**: Always cleanup after labs!

```bash
# After each lab
cd labs/lab-XX/
./cleanup.sh

# Monitor costs
python3 cost-calculator/calculator.py --all

# Set billing alert (do this FIRST!)
aws budgets create-budget --budget file://budget.json
```

## Estimated Lab Costs

| Lab Category | Hourly | 1-Hour Lab | 24/7 Month |
|--------------|--------|------------|------------|
| Networking (1-5) | $0.05-0.50 | $0.05-0.50 | $36-365 |
| EKS (6-10) | $0.10-0.50 | $0.10-0.50 | $73-365 |
| Storage (11-15) | $0.05-0.40 | $0.05-0.40 | $36-292 |
| **GPU (16-20)** | **$0.92-3.06** | **$0.92-3.06** | **$672-2,234** |
| Hybrid (21-25) | $0.00-0.30 | $0.00-0.30 | $0-219 |

**Your monthly homelab cost**: ~$797/mo
**Recommended AWS budget for labs**: $200/mo

## Support & Expansion

### Expanding Template Labs

To expand any template lab (02-05, 07-15, 17-22, 24-25):

1. Review complete lab examples (01, 06, 16, 23)
2. Copy structure from similar complete lab
3. Customize CloudFormation/Terraform for specific service
4. Update cost estimates based on AWS pricing
5. Map to your specific homelab equivalent

### Getting Help

- CloudFormation syntax: https://docs.aws.amazon.com/AWSCloudFormation/
- Terraform AWS provider: https://registry.terraform.io/providers/hashicorp/aws/
- AWS Pricing: https://calculator.aws/
- SAA Exam guide: https://aws.amazon.com/certification/

## Key Takeaways

1. **Your homelab is cost-effective** for 24/7 GPU workloads (14x cheaper than AWS)
2. **Use AWS for**:
   - SAA certification learning
   - High availability requirements
   - Burst capacity beyond 4 GPUs
   - Disaster recovery
3. **Hybrid strategy** (~$1,097/mo) gives best of both worlds
4. **Always cleanup** resources after labs to avoid surprise bills

## Cost Calculator Usage

```bash
# Compare all options
python3 cost-calculator/calculator.py --all

# Homelab TCO only
python3 cost-calculator/calculator.py --homelab

# AWS equivalents
python3 cost-calculator/calculator.py --aws
python3 cost-calculator/calculator.py --aws --spot

# Specific lab cost
python3 cost-calculator/calculator.py --lab 16

# Hybrid strategy
python3 cost-calculator/calculator.py --hybrid
```

## Repository Structure

```
aws-saa-labs/
├── README.md                    # Main overview
├── LABS-INDEX.md               # This file
├── cost-calculator/
│   ├── calculator.py           # Cost analysis tool
│   └── setup-alerts.sh         # Billing alerts
├── labs/
│   ├── lab-01/                 # ✅ Complete VPC lab
│   ├── lab-06/                 # ✅ Complete EKS lab
│   ├── lab-16/                 # ✅ Complete GPU lab
│   ├── lab-23/                 # ✅ Complete cost lab
│   └── lab-XX/                 # 📝 Template labs
└── shared/
    ├── scripts/
    └── policies/
```

## Contribution

This is a personal learning repository. Feel free to:
- Expand template labs based on your needs
- Add CloudFormation/Terraform implementations
- Share cost optimization discoveries
- Document homelab-to-AWS migration experiences

## License

MIT License - Use freely for your AWS certification journey!

---

**Remember**: Homelab for 24/7 GPU workloads, AWS for everything else!
