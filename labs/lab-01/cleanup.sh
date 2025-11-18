#!/bin/bash
# Lab 1 Cleanup Script - Delete all VPC resources
# This prevents ongoing charges for NAT Gateways ($0.045/hour each)

set -e

STACK_NAME="${1:-homelab-vpc-lab01}"
REGION="${2:-us-east-1}"

echo "================================================"
echo "Lab 1: VPC Cleanup Script"
echo "================================================"
echo "Stack: $STACK_NAME"
echo "Region: $REGION"
echo ""

# Check if stack exists
if ! aws cloudformation describe-stacks \
    --stack-name "$STACK_NAME" \
    --region "$REGION" &>/dev/null; then
    echo "❌ Stack '$STACK_NAME' not found in region $REGION"
    echo ""
    echo "Available stacks:"
    aws cloudformation list-stacks \
        --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE \
        --region "$REGION" \
        --query 'StackSummaries[*].StackName' \
        --output table
    exit 1
fi

echo "📊 Current stack resources:"
aws cloudformation describe-stack-resources \
    --stack-name "$STACK_NAME" \
    --region "$REGION" \
    --query 'StackResources[*].[ResourceType,LogicalResourceId,ResourceStatus]' \
    --output table

echo ""
echo "⚠️  This will delete:"
echo "  - VPC and all subnets"
echo "  - NAT Gateways (stops hourly charges)"
echo "  - Internet Gateway"
echo "  - Route tables"
echo "  - Elastic IPs"
echo "  - VPC Flow Logs"
echo ""
read -p "Continue with deletion? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "❌ Cleanup cancelled"
    exit 0
fi

echo ""
echo "🗑️  Deleting stack: $STACK_NAME"
aws cloudformation delete-stack \
    --stack-name "$STACK_NAME" \
    --region "$REGION"

echo "⏳ Waiting for stack deletion (this may take 5-10 minutes due to NAT Gateway deletion)..."
echo "   NAT Gateways take the longest to delete - be patient!"
echo ""

# Show progress
aws cloudformation wait stack-delete-complete \
    --stack-name "$STACK_NAME" \
    --region "$REGION" &

WAIT_PID=$!

while kill -0 $WAIT_PID 2>/dev/null; do
    STATUS=$(aws cloudformation describe-stacks \
        --stack-name "$STACK_NAME" \
        --region "$REGION" \
        --query 'Stacks[0].StackStatus' \
        --output text 2>/dev/null || echo "DELETE_COMPLETE")

    if [ "$STATUS" = "DELETE_COMPLETE" ]; then
        break
    fi

    echo "   Status: $STATUS (checking again in 10s...)"
    sleep 10
done

wait $WAIT_PID 2>/dev/null || true

echo ""
echo "✅ Stack deleted successfully!"
echo ""
echo "💰 Cost savings: ~\$0.045-0.135/hour (depending on NAT Gateway config)"
echo ""
echo "📝 Homelab equivalent: Like shutting down your physical network"
echo "   (but in AWS, you can recreate it in 5 minutes with the same template!)"
echo ""
echo "Next steps:"
echo "  - Verify deletion: aws cloudformation list-stacks --region $REGION"
echo "  - Check for orphaned resources: aws ec2 describe-vpcs --region $REGION"
echo "  - Proceed to Lab 2: VPC Peering and Transit Gateway"
echo ""
