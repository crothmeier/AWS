#!/bin/bash
# Quick script to create placeholder READMEs for all remaining labs

# Labs 3-5, 7-15, 17-22, 24-25
for lab in 03 04 05 07 08 09 10 11 12 13 14 15 17 18 19 20 21 22 24 25; do
  mkdir -p "/home/user/AWS/labs/lab-$lab/terraform"
  
  # Create basic README
  cat > "/home/user/AWS/labs/lab-$lab/README.md" << EOF
# Lab $lab: [To Be Completed]

## Overview
This lab provides hands-on experience with AWS services mapped to your homelab setup.

**Status**: Starter template - See main README and Lab 01/06/16/23 for complete examples

## Quick Reference

- **Time**: 30-60 minutes
- **Cost**: See cost-estimate.md
- **Prerequisites**: AWS account, CLI configured

## Files Included

- \`cloudformation.yaml\` - CloudFormation template
- \`terraform/\` - Terraform implementation
- \`cost-estimate.md\` - Pricing breakdown
- \`cleanup.sh\` - Resource cleanup script
- \`homelab-comparison.md\` - Mapping to your homelab

## Deployment

\`\`\`bash
# CloudFormation
aws cloudformation create-stack \\
  --stack-name lab-$lab-stack \\
  --template-body file://cloudformation.yaml

# Terraform
cd terraform/ && terraform init && terraform apply

# Cleanup
./cleanup.sh
\`\`\`

## Resources

- See Lab 01 for complete VPC example
- See Lab 06 for complete EKS example  
- See Lab 16 for complete GPU example
- See Lab 23 for cost optimization

## Next Steps

Build on this template based on the lab description in the main README.md
EOF

  # Create basic cleanup script
  cat > "/home/user/AWS/labs/lab-$lab/cleanup.sh" << 'EOF'
#!/bin/bash
STACK_NAME="${1:-lab-$lab-stack}"
echo "Cleaning up Lab $lab..."
aws cloudformation delete-stack --stack-name "$STACK_NAME"
aws cloudformation wait stack-delete-complete --stack-name "$STACK_NAME"
echo "✅ Cleanup complete"
EOF
  chmod +x "/home/user/AWS/labs/lab-$lab/cleanup.sh"
  
  # Create basic cost estimate
  cat > "/home/user/AWS/labs/lab-$lab/cost-estimate.md" << EOF
# Lab $lab: Cost Estimate

## Hourly Cost
- Estimated: \$0.05 - \$0.50/hour (varies by lab)

## Monthly Cost (if running 24/7)
- Estimated: \$36 - \$365/month

## Lab Duration Cost
- Complete lab in 1 hour: \$0.05 - \$0.50

## Cost Optimization
- Delete resources immediately after lab
- Use spot instances where applicable
- Set billing alerts

See \`/cost-calculator/calculator.py --lab $lab\` for detailed breakdown.
EOF

  # Create basic homelab comparison
  cat > "/home/user/AWS/labs/lab-$lab/homelab-comparison.md" << EOF
# Lab $lab: Homelab Comparison

## Your Homelab Setup
- See main README.md for your complete homelab architecture

## AWS Equivalent
- This lab demonstrates the AWS managed service equivalent

## Key Differences
- Homelab: Self-managed, fixed cost, single location
- AWS: Managed service, variable cost, multi-AZ

## Migration Notes
- Map your homelab components to AWS services
- Consider hybrid approach for cost optimization

See Lab 23 for comprehensive cost comparisons.
EOF

done

echo "✅ Created placeholder files for remaining labs"
