# Lab 6: Amazon EKS Cluster Basics

## Overview
Deploy a managed Kubernetes cluster on AWS - the cloud equivalent of your K3s homelab setup.

**Homelab Equivalent**: Your K3s 4-node cluster

**Time**: 60 minutes | **Cost**: ~$0.10/hour (EKS control plane) + node costs

## What You'll Build

- EKS cluster (managed Kubernetes control plane)
- 2-node worker node group (t3.medium)
- kubectl configured for cluster access
- Sample nginx deployment

## Homelab to EKS Comparison

| Your K3s Homelab | Amazon EKS |
|------------------|------------|
| Manual K3s install on nodes | Managed control plane |
| etcd on master nodes | AWS-managed etcd (HA across 3 AZs) |
| Self-managed upgrades | Managed upgrades |
| 4 physical nodes | Elastic node groups (scale 0-100+) |
| Single location | Multi-AZ by default |
| $0/mo (you own hardware) | $73/mo control plane + node costs |

## Prerequisites

- Completed Lab 1 (VPC) or use existing VPC
- kubectl installed locally
- AWS CLI configured
- eksctl (optional but recommended)

## Quick Deploy

### Option 1: eksctl (fastest)

```bash
eksctl create cluster \
  --name homelab-eks-cluster \
  --region us-east-1 \
  --nodegroup-name standard-workers \
  --node-type t3.medium \
  --nodes 2 \
  --nodes-min 1 \
  --nodes-max 4 \
  --managed
```

### Option 2: CloudFormation

```bash
aws cloudformation create-stack \
  --stack-name homelab-eks-lab06 \
  --template-body file://cloudformation.yaml \
  --capabilities CAPABILITY_IAM \
  --parameters ParameterKey=ClusterName,ParameterValue=homelab-eks
```

### Option 3: Terraform

```bash
cd terraform/
terraform init
terraform apply -var="cluster_name=homelab-eks"
```

## Post-Deployment

```bash
# Configure kubectl
aws eks update-kubeconfig --name homelab-eks-cluster --region us-east-1

# Verify nodes
kubectl get nodes

# Deploy test application
kubectl create deployment nginx --image=nginx
kubectl expose deployment nginx --port=80 --type=LoadBalancer
kubectl get svc
```

## Key Differences from K3s

1. **Control Plane**: AWS manages for you (no ssh access to masters)
2. **Networking**: Uses AWS VPC CNI plugin (not Flannel)
3. **Storage**: EBS CSI driver (not local storage)
4. **Load Balancing**: Automatically provisions AWS ALB/NLB
5. **Cost**: Pay per hour for control plane + nodes

## SAA Exam Tips

- EKS control plane runs in AWS-managed account (you can't see it)
- Minimum 2 subnets in different AZs required
- Worker nodes run in your VPC/subnets
- Can use Fargate for serverless pods (Lab 8)
- Integrates with IAM for authentication

## Cleanup

```bash
./cleanup.sh
# Or manually:
kubectl delete svc --all
kubectl delete deployment --all
aws cloudformation delete-stack --stack-name homelab-eks-lab06
```

See [cost-estimate.md](./cost-estimate.md) for detailed pricing.
