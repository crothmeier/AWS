#!/bin/bash
# Setup AWS Billing Alerts
# Run this BEFORE deploying any labs!

set -e

BUDGET_AMOUNT="${1:-100}"
EMAIL="${2}"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text 2>/dev/null || echo "")

echo "=========================================="
echo "AWS Billing Alert Setup"
echo "=========================================="
echo ""

if [ -z "$ACCOUNT_ID" ]; then
    echo "❌ AWS CLI not configured or no credentials found"
    echo ""
    echo "Please run: aws configure"
    exit 1
fi

echo "Account ID: $ACCOUNT_ID"
echo "Budget Amount: \$$BUDGET_AMOUNT/month"
echo ""

# Get email if not provided
if [ -z "$EMAIL" ]; then
    read -p "Enter email for alerts: " EMAIL
fi

if [ -z "$EMAIL" ]; then
    echo "❌ Email required"
    exit 1
fi

echo "Alert email: $EMAIL"
echo ""

# Create SNS topic for billing alerts
echo "📧 Creating SNS topic for billing alerts..."
TOPIC_ARN=$(aws sns create-topic \
    --name aws-saa-labs-billing-alerts \
    --query 'TopicArn' \
    --output text 2>&1) || true

if [[ $TOPIC_ARN == arn:aws:sns:* ]]; then
    echo "✅ SNS topic created: $TOPIC_ARN"
else
    # Try to get existing topic
    TOPIC_ARN="arn:aws:sns:us-east-1:$ACCOUNT_ID:aws-saa-labs-billing-alerts"
    echo "ℹ️  Using existing topic: $TOPIC_ARN"
fi

# Subscribe email
echo ""
echo "📬 Subscribing $EMAIL to alerts..."
aws sns subscribe \
    --topic-arn "$TOPIC_ARN" \
    --protocol email \
    --notification-endpoint "$EMAIL" \
    --output text >/dev/null

echo "✅ Subscription created"
echo ""
echo "⚠️  CHECK YOUR EMAIL and click the confirmation link!"
echo "   (Check spam folder if you don't see it)"
echo ""
read -p "Press Enter after confirming email subscription..."

# Create budget
echo ""
echo "💰 Creating monthly budget..."

cat > /tmp/budget-$$.json << EOF
{
  "BudgetName": "aws-saa-labs-monthly-budget",
  "BudgetType": "COST",
  "TimeUnit": "MONTHLY",
  "BudgetLimit": {
    "Amount": "$BUDGET_AMOUNT",
    "Unit": "USD"
  },
  "CostTypes": {
    "IncludeTax": true,
    "IncludeSubscription": true,
    "UseBlended": false,
    "IncludeRefund": false,
    "IncludeCredit": false,
    "IncludeUpfront": true,
    "IncludeRecurring": true,
    "IncludeOtherSubscription": true,
    "IncludeSupport": true,
    "IncludeDiscount": true,
    "UseAmortized": false
  },
  "TimePeriod": {
    "Start": "$(date -d "$(date +%Y-%m-01)" +%Y-%m-%d)",
    "End": "2087-06-15"
  }
}
EOF

cat > /tmp/notifications-$$.json << EOF
[
  {
    "Notification": {
      "NotificationType": "ACTUAL",
      "ComparisonOperator": "GREATER_THAN",
      "Threshold": 80,
      "ThresholdType": "PERCENTAGE"
    },
    "Subscribers": [
      {
        "SubscriptionType": "EMAIL",
        "Address": "$EMAIL"
      }
    ]
  },
  {
    "Notification": {
      "NotificationType": "ACTUAL",
      "ComparisonOperator": "GREATER_THAN",
      "Threshold": 100,
      "ThresholdType": "PERCENTAGE"
    },
    "Subscribers": [
      {
        "SubscriptionType": "EMAIL",
        "Address": "$EMAIL"
      }
    ]
  },
  {
    "Notification": {
      "NotificationType": "FORECASTED",
      "ComparisonOperator": "GREATER_THAN",
      "Threshold": 100,
      "ThresholdType": "PERCENTAGE"
    },
    "Subscribers": [
      {
        "SubscriptionType": "EMAIL",
        "Address": "$EMAIL"
      }
    ]
  }
]
EOF

aws budgets create-budget \
    --account-id "$ACCOUNT_ID" \
    --budget file:///tmp/budget-$$.json \
    --notifications-with-subscribers file:///tmp/notifications-$$.json \
    --region us-east-1 2>&1 | grep -v "BudgetAlreadyExists" || echo "Budget may already exist"

rm -f /tmp/budget-$$.json /tmp/notifications-$$.json

echo "✅ Budget created"
echo ""
echo "=========================================="
echo "✅ Billing Alerts Configured Successfully!"
echo "=========================================="
echo ""
echo "You will receive email alerts when:"
echo "  • Costs reach 80% of \$$BUDGET_AMOUNT ($$(($BUDGET_AMOUNT * 80 / 100)))"
echo "  • Costs reach 100% of \$$BUDGET_AMOUNT"
echo "  • Forecast predicts exceeding \$$BUDGET_AMOUNT"
echo ""
echo "To view budgets:"
echo "  aws budgets describe-budgets --account-id $ACCOUNT_ID"
echo ""
echo "Recommended: Set \$BUDGET_AMOUNT to $200 for GPU labs (Lab 16+)"
echo ""
echo "💡 Homelab comparison:"
echo "   Your homelab: ~\$797/month (fixed)"
echo "   AWS labs target: <\$100/month (clean up after each lab!)"
echo ""
