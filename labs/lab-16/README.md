# Lab 16: P3 Instances for ML Training

## Overview
Run GPU workloads on AWS P3 instances - the cloud equivalent of your 4x RTX 3090 homelab nodes.

**Homelab Equivalent**: Your 4 GPU compute nodes with RTX 3090s

**Time**: 40 minutes | **Cost**: ~$3.06/hour (p3.2xlarge) to $24.48/hour (p3.16xlarge)

## What You'll Build

- P3.2xlarge instance (1x V100 GPU, 16GB GPU RAM)
- CUDA and nvidia-docker installed
- Sample PyTorch training job
- CloudWatch GPU metrics

## GPU Comparison: Your Homelab vs AWS

| Specification | Your RTX 3090 x4 | AWS p3.2xlarge | AWS p3.8xlarge | AWS p3.16xlarge |
|---------------|------------------|----------------|----------------|-----------------|
| **GPUs** | 4x RTX 3090 | 1x V100 | 4x V100 | 8x V100 |
| **GPU Memory** | 4x 24GB = 96GB | 16GB | 64GB | 128GB |
| **FP32 Performance** | ~142 TFLOPS | 15.7 TFLOPS | 62.8 TFLOPS | 125 TFLOPS |
| **Tensor Cores** | Yes (3rd gen) | Yes (1st gen) | Yes (1st gen) | Yes (1st gen) |
| **vCPUs** | Varies | 8 | 32 | 64 |
| **RAM** | Varies | 61 GB | 244 GB | 488 GB |
| **Network** | 25 GbE | Up to 10 Gbps | 10 Gbps | 25 Gbps |
| **Cost/hour** | ~$0.28 (electricity) | $3.06 | $12.24 | $24.48 |
| **Cost/month 24/7** | ~$200 + capital | $2,234 | $8,935 | $17,870 |
| **Spot cost/hour** | N/A | ~$0.92 | ~$3.67 | ~$7.34 |

## Your Use Case Analysis

**Your setup**: 4x RTX 3090 running 24/7
- Capital cost: ~$8,000 (GPUs + infrastructure)
- Power: ~1200W = ~$90/mo
- Amortized: ~$222/mo (over 3 years)
- **Total: ~$312/mo**

**AWS equivalent (4x V100 = p3.8xlarge)**:
- On-demand 24/7: $8,935/mo ❌ **29x more expensive**
- Spot instances 24/7: ~$2,681/mo ❌ **Still 8.5x more**
- On-demand 8hrs/day: ~$2,979/mo ❌ **Still 9.5x more**
- Spot 8hrs/day: ~$894/mo ✅ **2.8x more (acceptable for burst)**

**Verdict**: Keep your homelab for 24/7 GPU! Use AWS for:
- Burst capacity beyond 4 GPUs
- Testing different GPU types (A100, H100)
- Short-term projects
- Backup compute during hardware failures

## When AWS P3 Makes Sense

1. **Burst workloads**: Need 8 GPUs for 2 days/month = $1,176 (on-demand) vs buying 4 more RTX 3090s
2. **Experimentation**: Test V100 vs A100 vs Inferentia without buying
3. **Scaling**: Training job needs 64 GPUs (p3dn.24xlarge) - impossible in homelab
4. **Disaster recovery**: Homelab power outage, move training to AWS temporarily

## Quick Start

```bash
# Launch p3.2xlarge with Deep Learning AMI
aws ec2 run-instances \
  --image-id ami-0c55b159cbfafe1f0 \  # Deep Learning AMI
  --instance-type p3.2xlarge \
  --subnet-id subnet-xxx \
  --security-group-ids sg-xxx \
  --key-name your-key \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=gpu-training}]'

# SSH and verify GPU
ssh -i key.pem ubuntu@instance-ip
nvidia-smi
```

## Sample PyTorch Training

```python
import torch
import torch.nn as nn

# Verify CUDA
print(f"CUDA available: {torch.cuda.is_available()}")
print(f"GPU: {torch.cuda.get_device_name(0)}")

# Simple model
model = nn.Linear(1000, 1000).cuda()
data = torch.randn(100, 1000).cuda()

# Training loop
for epoch in range(100):
    output = model(data)
    loss = output.sum()
    loss.backward()
    print(f"Epoch {epoch}, Loss: {loss.item()}")
```

## Cost Optimization

### 1. Use Spot Instances (70% savings)

```bash
# Request spot instance
aws ec2 request-spot-instances \
  --spot-price "1.00" \
  --instance-count 1 \
  --type "one-time" \
  --launch-specification file://spot-spec.json
```

**Risk**: Can be interrupted with 2-min warning. Use for:
- Checkpointed training (save every N steps)
- Fault-tolerant workloads
- Non-urgent experiments

### 2. Use Savings Plans

If you commit to AWS (unlikely for you), Savings Plans offer 30-40% discount.

### 3. Use Right Instance Type

| Workload | Recommended Instance |
|----------|---------------------|
| Small models, testing | g4dn.xlarge ($0.526/hr, T4 GPU) |
| Production training | p3.2xlarge ($3.06/hr, V100) |
| Large-scale training | p4d.24xlarge ($32.77/hr, 8x A100) |
| Inference only | g5.xlarge ($1.006/hr, A10G) or Inferentia |

### 4. Schedule Stop/Start

Unlike your homelab, turn off when not in use:

```bash
# Stop instance (stop charges, keep EBS)
aws ec2 stop-instances --instance-ids i-xxx

# Start when needed
aws ec2 start-instances --instance-ids i-xxx
```

## Hybrid Strategy: Homelab + AWS

**Recommended approach for your use case**:

1. **Primary compute**: Your 4x RTX 3090 homelab (24/7 workloads)
2. **Burst capacity**: AWS P3 spot instances when you need >4 GPUs
3. **Experiments**: Try new models on different GPU types in AWS
4. **DR/Backup**: If homelab down, failover critical jobs to AWS

**Example scenario**:
- Month 1-11: 100% homelab ($312/mo)
- Month 12: Need 8 GPUs for week-long training
  - Use p3.8xlarge spot: 168 hours × $3.67 = $616
  - Total: $312 + $616 = $928 that month
  - Still cheaper than buying 4 more GPUs!

## Monitoring GPU Usage

```bash
# Install CloudWatch agent for GPU metrics
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
sudo rpm -i amazon-cloudwatch-agent.rpm

# Configure GPU metrics
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -s \
  -c file:///opt/aws/amazon-cloudwatch-agent/etc/config.json
```

## SAA Exam Tips

- P3 instances use NVIDIA V100 (older generation, but still powerful)
- P4 instances use A100 (newer, more expensive)
- G4 instances use T4 (inference-optimized, cheaper)
- Enhanced networking automatically enabled (25 Gbps on p3.16xlarge)
- Must use VPC (no EC2-Classic)
- EBS-optimized by default

## Cleanup

```bash
# Terminate instance
aws ec2 terminate-instances --instance-ids i-xxx

# Verify no orphaned volumes
aws ec2 describe-volumes --filters "Name=status,Values=available"
```

**IMPORTANT**: GPU instances are expensive! Always cleanup to avoid surprise bills.

## Next Steps

- **Lab 17**: Run GPU workloads in EKS (K3s + GPU)
- **Lab 19**: Use Spot Fleet for cost-optimized GPU
- **Lab 20**: Try Elastic Inference for cheaper inference

See [cost-estimate.md](./cost-estimate.md) for detailed pricing scenarios.
