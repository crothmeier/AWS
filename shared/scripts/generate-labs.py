#!/usr/bin/env python3
"""
Generate AWS SAA lab content for labs 2-25
This script creates comprehensive lab content matching the homelab-to-cloud pattern
"""

import os
import json

# Lab definitions with all metadata
LABS = {
    2: {
        "title": "VPC Peering and Transit Gateway",
        "homelab": "Connecting multiple networks via router",
        "services": "VPC Peering, Transit Gateway",
        "time": "30 min",
        "cost_hour": "0.05"
    },
    3: {
        "title": "Site-to-Site VPN Connection",
        "homelab": "VPN tunnel to remote site/pfSense",
        "services": "VPN Gateway, Customer Gateway",
        "time": "45 min",
        "cost_hour": "0.05"
    },
    4: {
        "title": "Enhanced Networking and Placement Groups",
        "homelab": "25GbE networking, NUMA optimization",
        "services": "Enhanced Networking, Placement Groups",
        "time": "30 min",
        "cost_hour": "0.50"
    },
    5: {
        "title": "Network Load Balancer and Security",
        "homelab": "HAProxy/Nginx load balancing",
        "services": "NLB, ALB, Security Groups",
        "time": "40 min",
        "cost_hour": "0.02"
    },
    6: {
        "title": "EKS Cluster Basics",
        "homelab": "K3s cluster setup",
        "services": "EKS, kubectl",
        "time": "60 min",
        "cost_hour": "0.10"
    },
    7: {
        "title": "EKS Managed Node Groups",
        "homelab": "K3s worker nodes",
        "services": "EKS Node Groups, Auto Scaling",
        "time": "45 min",
        "cost_hour": "0.30"
    },
    8: {
        "title": "EKS Fargate Serverless Pods",
        "homelab": "Serverless container execution",
        "services": "EKS Fargate",
        "time": "40 min",
        "cost_hour": "0.15"
    },
    9: {
        "title": "EKS Service Mesh with App Mesh",
        "homelab": "Istio/Service mesh patterns",
        "services": "AWS App Mesh, EKS",
        "time": "50 min",
        "cost_hour": "0.05"
    },
    10: {
        "title": "EKS CI/CD Pipeline",
        "homelab": "GitOps with ArgoCD/Flux",
        "services": "CodePipeline, CodeBuild, EKS",
        "time": "60 min",
        "cost_hour": "0.10"
    },
    11: {
        "title": "EBS Volume Types and Performance",
        "homelab": "Local SSDs, ZFS vdevs",
        "services": "EBS gp3, io2, IOPS",
        "time": "30 min",
        "cost_hour": "0.20"
    },
    12: {
        "title": "EBS Snapshots and Lifecycle",
        "homelab": "ZFS snapshots, send/receive",
        "services": "EBS Snapshots, Data Lifecycle Manager",
        "time": "35 min",
        "cost_hour": "0.05"
    },
    13: {
        "title": "EBS Multi-Attach and RAID",
        "homelab": "Shared storage, RAID arrays",
        "services": "EBS Multi-Attach, RAID 0/1",
        "time": "40 min",
        "cost_hour": "0.40"
    },
    14: {
        "title": "EFS Shared File Storage",
        "homelab": "NFS server and mounts",
        "services": "Amazon EFS, NFS v4.1",
        "time": "30 min",
        "cost_hour": "0.05"
    },
    15: {
        "title": "FSx for Lustre High-Performance Storage",
        "homelab": "High-performance parallel filesystem",
        "services": "FSx for Lustre, S3 integration",
        "time": "45 min",
        "cost_hour": "0.40"
    },
    16: {
        "title": "P3 Instances for ML Training",
        "homelab": "4x RTX 3090 GPU nodes",
        "services": "P3 instances, NVIDIA drivers",
        "time": "40 min",
        "cost_hour": "3.06"
    },
    17: {
        "title": "GPU Node Groups in EKS",
        "homelab": "K3s with GPU scheduling",
        "services": "EKS, GPU nodes, nvidia-device-plugin",
        "time": "50 min",
        "cost_hour": "3.50"
    },
    18: {
        "title": "EC2 Auto Scaling Mixed Instances",
        "homelab": "Dynamic cluster scaling",
        "services": "Auto Scaling, Mixed Instance Policy",
        "time": "45 min",
        "cost_hour": "0.50"
    },
    19: {
        "title": "Spot Fleet for Cost-Optimized GPU",
        "homelab": "Reduce GPU compute costs",
        "services": "EC2 Spot Fleet, Spot Instances",
        "time": "40 min",
        "cost_hour": "0.92"
    },
    20: {
        "title": "Elastic Inference and Inferentia",
        "homelab": "Cost-effective inference",
        "services": "Elastic Inference, Inferentia",
        "time": "35 min",
        "cost_hour": "0.25"
    },
    21: {
        "title": "Storage Gateway Hybrid Storage",
        "homelab": "Integrate on-prem with cloud",
        "services": "Storage Gateway, S3",
        "time": "50 min",
        "cost_hour": "0.15"
    },
    22: {
        "title": "Direct Connect with VPN Failover",
        "homelab": "Dedicated fiber connection",
        "services": "Direct Connect, VPN",
        "time": "60 min",
        "cost_hour": "0.30"
    },
    23: {
        "title": "Cost Optimization Strategies",
        "homelab": "Compare $2k/mo homelab to AWS",
        "services": "Cost Explorer, Reserved Instances, Savings Plans",
        "time": "45 min",
        "cost_hour": "0.00"
    },
    24: {
        "title": "Multi-Region CloudFormation Deployment",
        "homelab": "Deploy across multiple regions",
        "services": "CloudFormation StackSets",
        "time": "40 min",
        "cost_hour": "0.05"
    },
    25: {
        "title": "Comprehensive Monitoring and Observability",
        "homelab": "Prometheus/Grafana monitoring",
        "services": "CloudWatch, X-Ray, CloudTrail",
        "time": "50 min",
        "cost_hour": "0.10"
    }
}

print("Lab metadata generated. Use this data structure to create remaining labs.")
print(f"Total labs: {len(LABS)}")
