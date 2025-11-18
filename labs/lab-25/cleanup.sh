#!/bin/bash
STACK_NAME="${1:-lab-$lab-stack}"
echo "Cleaning up Lab $lab..."
aws cloudformation delete-stack --stack-name "$STACK_NAME"
aws cloudformation wait stack-delete-complete --stack-name "$STACK_NAME"
echo "✅ Cleanup complete"
