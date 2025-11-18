# Lab 03: [To Be Completed]

## Overview
This lab provides hands-on experience with AWS services mapped to your homelab setup.

**Status**: Starter template - See main README and Lab 01/06/16/23 for complete examples

## Quick Reference

- **Time**: 30-60 minutes
- **Cost**: See cost-estimate.md
- **Prerequisites**: AWS account, CLI configured

## Files Included

- `cloudformation.yaml` - CloudFormation template
- `terraform/` - Terraform implementation
- `cost-estimate.md` - Pricing breakdown
- `cleanup.sh` - Resource cleanup script
- `homelab-comparison.md` - Mapping to your homelab

## Deployment

```bash
# CloudFormation
aws cloudformation create-stack \
  --stack-name lab-03-stack \
  --template-body file://cloudformation.yaml

# Terraform
cd terraform/ && terraform init && terraform apply

# Cleanup
./cleanup.sh
```

## Resources

- See Lab 01 for complete VPC example
- See Lab 06 for complete EKS example  
- See Lab 16 for complete GPU example
- See Lab 23 for cost optimization

## Next Steps

Build on this template based on the lab description in the main README.md
