# AWS Solutions Architect Associate - Homelab to Cloud Labs

This repository contains 25 hands-on labs designed to translate on-premises homelab skills to AWS cloud services, specifically targeted at AWS SAA-C03 exam preparation.

## Homelab → AWS Service Mapping

| Homelab Component | AWS Equivalent | Lab Coverage |
|------------------|----------------|--------------|
| 4x GPU Nodes | EC2 P3/P4/G5 Instances | Labs 16-20 |
| 25GbE Networking | Direct Connect, Enhanced Networking | Labs 4, 22 |
| ZFS Storage | EBS gp3/io2, Snapshots | Labs 11-13 |
| K3s Cluster | Amazon EKS | Labs 6-10 |
| NFS Shares | Amazon EFS | Lab 14 |
| Proxmox VMs | EC2 Instances, Auto Scaling | Labs 2-3, 18 |

## Cost Comparison

**Your Homelab**: ~$2,000/month (capital + operational)
**AWS Equivalent**: Variable based on usage patterns
- Always-on production-like: $4,500-6,000/month
- Dev/Test (12hrs/day): $2,200-3,000/month
- Spot instances + scheduled: $1,200-1,800/month

See [cost-calculator/](./cost-calculator/) for detailed breakdowns.

## Lab Structure

Each lab includes:
- 📋 **README.md** - Lab objectives and instructions
- ☁️ **cloudformation.yaml** - AWS CloudFormation template
- 🏗️ **terraform/** - Terraform alternative implementation
- 💰 **cost-estimate.md** - Pricing breakdown
- 🧹 **cleanup.sh** - Resource cleanup script
- 🏠 **homelab-comparison.md** - How this maps to your setup

## Labs Overview

### Section 1: Networking & Connectivity (Labs 1-5)
1. **Multi-AZ VPC with Isolated Subnets** - Like your VLAN segmentation
2. **VPC Peering and Transit Gateway** - Inter-cluster networking
3. **VPN and Direct Connect Hybrid** - Connecting to on-prem
4. **Enhanced Networking with Placement Groups** - High-bandwidth like 25GbE
5. **Network Security Groups and NACLs** - Firewall rules translation

### Section 2: Container Orchestration (Labs 6-10)
6. **EKS Cluster Basics** - K3s to EKS migration
7. **EKS with Managed Node Groups** - Worker node management
8. **EKS Fargate for Serverless Pods** - Serverless containers
9. **EKS Service Mesh with App Mesh** - Advanced networking
10. **EKS CI/CD with CodePipeline** - GitOps workflows

### Section 3: Storage Solutions (Labs 11-15)
11. **EBS Volume Types and IOPS** - Block storage like ZFS
12. **EBS Snapshots and Lifecycle** - ZFS snapshot equivalent
13. **EBS Multi-Attach and RAID** - Advanced configurations
14. **EFS for Shared File Storage** - NFS replacement
15. **FSx for Lustre High-Performance** - GPU workload storage

### Section 4: GPU & Compute (Labs 16-20)
16. **P3 Instances for ML Training** - GPU node setup
17. **GPU Node Groups in EKS** - K8s GPU scheduling
18. **EC2 Auto Scaling with Mixed Instances** - Dynamic scaling
19. **Spot Fleet for Cost-Optimized GPU** - Reduce GPU costs
20. **Elastic Inference and Inferentia** - Cost-effective inference

### Section 5: Hybrid & Optimization (Labs 21-25)
21. **Hybrid Storage with Storage Gateway** - On-prem integration
22. **Direct Connect with VPN Failover** - Production connectivity
23. **Cost Optimization with Reserved Instances** - RI vs on-prem
24. **CloudFormation Stack Sets** - Multi-region deployment
25. **Comprehensive Monitoring with CloudWatch** - Observability

## Getting Started

### Prerequisites

```bash
# AWS CLI
aws --version  # Should be 2.x

# Terraform
terraform --version  # Should be 1.5+

# Python for cost calculator
python3 --version
pip3 install boto3 pandas

# jq for JSON parsing
jq --version
```

### Quick Start

```bash
# Clone the repository
git clone https://github.com/crothmeier/aws-saa-labs.git
cd aws-saa-labs

# Set up AWS credentials
aws configure

# Navigate to a lab
cd labs/lab-01-multi-az-vpc

# Deploy with CloudFormation
./deploy-cfn.sh

# Or deploy with Terraform
cd terraform
terraform init
terraform plan
terraform apply

# Clean up when done
cd ..
./cleanup.sh
```

## Cost Management

**IMPORTANT**: These labs can incur AWS costs. To minimize expenses:

1. **Always run cleanup scripts** after completing each lab
2. Use the **cost calculator** before deploying
3. Set up **billing alerts** (see [cost-calculator/setup-alerts.sh](./cost-calculator/setup-alerts.sh))
4. Deploy to **us-east-1** for lowest costs (unless testing multi-region)
5. Use **AWS Free Tier** eligible resources where possible

### Estimated Lab Costs

| Lab Section | Hourly Cost | Daily Cost (8hrs) |
|-------------|-------------|-------------------|
| Networking (1-5) | $0.50-2.00 | $4-16 |
| EKS (6-10) | $2.00-5.00 | $16-40 |
| Storage (11-15) | $1.00-3.00 | $8-24 |
| GPU (16-20) | $3.00-24.00 | $24-192 |
| Hybrid (21-25) | $1.50-4.00 | $12-32 |

## AWS SAA-C03 Exam Coverage

These labs cover key exam domains:
- ✅ **Domain 1**: Design Secure Architectures (30%)
- ✅ **Domain 2**: Design Resilient Architectures (26%)
- ✅ **Domain 3**: Design High-Performing Architectures (24%)
- ✅ **Domain 4**: Design Cost-Optimized Architectures (20%)

## Repository Structure

```
aws-saa-labs/
├── README.md (this file)
├── cost-calculator/
│   ├── calculator.py
│   ├── setup-alerts.sh
│   └── homelab-comparison.xlsx
├── labs/
│   ├── lab-01-multi-az-vpc/
│   ├── lab-02-vpc-peering/
│   ├── ...
│   └── lab-25-monitoring/
└── shared/
    ├── scripts/
    │   ├── wait-for-stack.sh
    │   └── validate-template.sh
    └── policies/
        └── common-iam-policies.json
```

## Learning Path

**Recommended order for homelab users**:

1. Start with **Lab 1** (VPC) - Foundation for everything
2. Complete **Labs 2-5** (Networking) - Understand AWS networking model
3. Jump to **Lab 6-7** (EKS basics) - Familiar K8s territory
4. Do **Lab 11-12** (EBS) - Storage fundamentals
5. Try **Lab 16** (P3 GPU) - Your sweet spot
6. Progress through remaining labs based on interest

**Exam-focused order**: Labs 1-25 in sequence (covers all domains systematically)

## Homelab Comparison Scenarios

Throughout these labs, you'll encounter realistic comparisons:

- "How do I replicate my ZFS pool's snapshot schedule?" → Lab 12
- "What's the AWS equivalent of my Proxmox HA cluster?" → Lab 18
- "How can I get 25GbE throughput in AWS?" → Lab 4
- "Where do I run my GPU workloads?" → Labs 16-17
- "How do I manage costs vs. my $2k/month homelab?" → Lab 23

## Contributing

Found an issue or want to improve a lab? PRs welcome!

## Resources

- [AWS SAA-C03 Exam Guide](https://aws.amazon.com/certification/certified-solutions-architect-associate/)
- [AWS Pricing Calculator](https://calculator.aws/)
- [AWS Free Tier](https://aws.amazon.com/free/)
- [Homelab to Cloud Migration Guide](./docs/migration-guide.md)

## License

MIT License - See LICENSE file

---

**Note**: This is a personal learning project. Always follow AWS best practices and security guidelines in production environments.
