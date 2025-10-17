#!/bin/bash
# Replace with your actual values before running
INSTANCE_ID="i-xxxxxxxxxxxxxxxxx"
ACCOUNT_ID="123456789012"
SNS_TOPIC_ARN="arn:aws:sns:ap-south-1:$ACCOUNT_ID:codtech-chaman2025-alerts"

# Create SNS Topic
aws sns create-topic --name codtech-chaman2025-alerts
aws sns subscribe --topic-arn $SNS_TOPIC_ARN --protocol email --notification-endpoint youremail@example.com

# CPU Alarm
aws cloudwatch put-metric-alarm \
  --alarm-name codtech-chaman2025-cpu-high \
  --metric-name CPUUtilization \
  --namespace AWS/EC2 \
  --statistic Average \
  --period 60 \
  --evaluation-periods 5 \
  --threshold 70 \
  --comparison-operator GreaterThanOrEqualToThreshold \
  --dimensions Name=InstanceId,Value=$INSTANCE_ID \
  --alarm-actions $SNS_TOPIC_ARN \
  --unit Percent

# Memory Alarm
aws cloudwatch put-metric-alarm \
  --alarm-name codtech-chaman2025-memory-high \
  --metric-name mem_used_percent \
  --namespace CWAgent \
  --statistic Average \
  --period 60 \
  --evaluation-periods 5 \
  --threshold 80 \
  --comparison-operator GreaterThanOrEqualToThreshold \
  --dimensions Name=InstanceId,Value=$INSTANCE_ID \
  --alarm-actions $SNS_TOPIC_ARN \
  --unit Percent

# Dashboard
aws cloudwatch put-dashboard \
  --dashboard-name codtech-chaman2025-dashboard \
  --dashboard-body file://cloudwatch_dashboard.json
