#!/usr/bin/env python3
"""
AWS SAA Labs Cost Calculator
Compare homelab costs to AWS equivalents
"""

import argparse
from datetime import datetime

# Pricing data (us-east-1, on-demand, as of 2024)
PRICING = {
    # Compute
    "ec2": {
        "t3.micro": 0.0104,
        "t3.small": 0.0208,
        "t3.medium": 0.0416,
        "t3.large": 0.0832,
        "t3.xlarge": 0.1664,
        "p3.2xlarge": 3.06,
        "p3.8xlarge": 12.24,
        "p3.16xlarge": 24.48,
        "p4d.24xlarge": 32.77,
        "g4dn.xlarge": 0.526,
        "g5.xlarge": 1.006,
    },
    # Storage
    "ebs": {
        "gp3_gb": 0.08,  # per GB-month
        "io2_gb": 0.125,
        "snapshot_gb": 0.05,
    },
    "efs": {
        "standard_gb": 0.30,  # per GB-month
        "ia_gb": 0.025,
    },
    "s3": {
        "standard_gb": 0.023,
        "glacier_ir_gb": 0.004,
        "glacier_deep_gb": 0.00099,
    },
    # Networking
    "networking": {
        "nat_gateway_hour": 0.045,
        "nat_gateway_gb": 0.045,
        "data_transfer_out_gb": 0.09,
        "elb_hour": 0.0225,
        "nlb_hour": 0.0225,
    },
    # Kubernetes
    "eks": {
        "control_plane_hour": 0.10,
    },
    # Spot discounts (approximate)
    "spot_discount": 0.70,  # 70% average discount
}

# Homelab costs
HOMELAB_COSTS = {
    "capital": {
        "gpu_servers": 8000,
        "networking": 2000,
        "storage": 3000,
        "ups": 1000,
        "rack": 1000,
        "total": 15000,
    },
    "monthly_operational": {
        "electricity": 180,
        "internet": 100,
        "cooling": 50,
        "maintenance": 50,
        "total": 380,
    },
    "amortization_months": 36,
}


def homelab_tco():
    """Calculate homelab Total Cost of Ownership"""
    capital_monthly = HOMELAB_COSTS["capital"]["total"] / HOMELAB_COSTS["amortization_months"]
    operational = HOMELAB_COSTS["monthly_operational"]["total"]
    total = capital_monthly + operational

    print("=" * 60)
    print("HOMELAB TOTAL COST OF OWNERSHIP")
    print("=" * 60)
    print(f"\nCapital Costs:")
    print(f"  GPU Servers (4x):       ${HOMELAB_COSTS['capital']['gpu_servers']:,}")
    print(f"  25GbE Networking:       ${HOMELAB_COSTS['capital']['networking']:,}")
    print(f"  ZFS Storage (20TB):     ${HOMELAB_COSTS['capital']['storage']:,}")
    print(f"  UPS Systems:            ${HOMELAB_COSTS['capital']['ups']:,}")
    print(f"  Rack & Infrastructure:  ${HOMELAB_COSTS['capital']['rack']:,}")
    print(f"  {'─' * 45}")
    print(f"  Total Capital:          ${HOMELAB_COSTS['capital']['total']:,}")
    print(f"\nMonthly Operational:")
    print(f"  Electricity (~2.5kW):   ${HOMELAB_COSTS['monthly_operational']['electricity']}/mo")
    print(f"  Internet (1Gbps):       ${HOMELAB_COSTS['monthly_operational']['internet']}/mo")
    print(f"  Cooling/HVAC:           ${HOMELAB_COSTS['monthly_operational']['cooling']}/mo")
    print(f"  Maintenance:            ${HOMELAB_COSTS['monthly_operational']['maintenance']}/mo")
    print(f"  {'─' * 45}")
    print(f"  Total Operational:      ${operational}/mo")
    print(f"\nAmortized Monthly Cost ({HOMELAB_COSTS['amortization_months']} months):")
    print(f"  Capital (amortized):    ${capital_monthly:.2f}/mo")
    print(f"  Operational:            ${operational:.2f}/mo")
    print(f"  {'─' * 45}")
    print(f"  TOTAL TCO:              ${total:.2f}/mo")
    print()
    return total


def aws_equivalent(spot=False, hours_per_day=24):
    """Calculate AWS equivalent infrastructure cost"""
    hours_per_month = hours_per_day * 30

    # Compute (4x GPU = 4x p3.2xlarge)
    gpu_hourly = PRICING["ec2"]["p3.2xlarge"] * 4
    if spot:
        gpu_hourly *= (1 - PRICING["spot_discount"])
    gpu_monthly = gpu_hourly * hours_per_month

    # EKS cluster (control plane + 4x t3.large nodes)
    eks_control_plane = PRICING["eks"]["control_plane_hour"] * 730  # Always on
    eks_nodes = PRICING["ec2"]["t3.large"] * 4 * hours_per_month
    eks_total = eks_control_plane + eks_nodes

    # Storage (20TB EBS)
    storage = 20000 * PRICING["ebs"]["gp3_gb"]

    # EFS (1TB)
    efs = 1000 * PRICING["efs"]["standard_gb"]

    # Networking (3 NAT Gateways)
    nat_gateways = PRICING["networking"]["nat_gateway_hour"] * 3 * 730
    nat_data = PRICING["networking"]["nat_gateway_gb"] * 200  # 200GB/mo estimate

    total = gpu_monthly + eks_total + storage + efs + nat_gateways + nat_data

    print("=" * 60)
    print(f"AWS EQUIVALENT INFRASTRUCTURE ({'SPOT' if spot else 'ON-DEMAND'})")
    print(f"Running {hours_per_day} hours/day")
    print("=" * 60)
    print(f"\nCompute:")
    print(f"  4x p3.2xlarge GPU:      ${gpu_monthly:,.2f}/mo")
    print(f"                          (${gpu_hourly:.2f}/hr × {hours_per_month:.0f} hrs)")
    print(f"\nKubernetes:")
    print(f"  EKS Control Plane:      ${eks_control_plane:.2f}/mo")
    print(f"  4x t3.large nodes:      ${eks_nodes:.2f}/mo")
    print(f"  EKS Total:              ${eks_total:.2f}/mo")
    print(f"\nStorage:")
    print(f"  20TB EBS gp3:           ${storage:.2f}/mo")
    print(f"  1TB EFS:                ${efs:.2f}/mo")
    print(f"\nNetworking:")
    print(f"  3x NAT Gateway:         ${nat_gateways:.2f}/mo")
    print(f"  NAT data (200GB):       ${nat_data:.2f}/mo")
    print(f"  {'─' * 45}")
    print(f"  TOTAL AWS COST:         ${total:,.2f}/mo")
    print()
    return total


def hybrid_strategy():
    """Calculate hybrid homelab + AWS strategy"""
    homelab_base = 797  # From TCO calculation

    # AWS components
    eks_prod = PRICING["eks"]["control_plane_hour"] * 730 + PRICING["ec2"]["t3.large"] * 2 * 730
    s3_backup = 5000 * PRICING["s3"]["glacier_ir_gb"]  # 5TB backup
    burst_gpu = PRICING["ec2"]["p3.2xlarge"] * (1 - PRICING["spot_discount"]) * 100  # 100 hrs/mo burst
    monitoring = 20  # CloudWatch
    nat = PRICING["networking"]["nat_gateway_hour"] * 730

    aws_total = eks_prod + s3_backup + burst_gpu + monitoring + nat
    total = homelab_base + aws_total

    print("=" * 60)
    print("HYBRID STRATEGY (RECOMMENDED)")
    print("=" * 60)
    print(f"\nHomelab (Primary):")
    print(f"  24/7 GPU training:      ${homelab_base:.2f}/mo")
    print(f"  K3s dev/test:           (included)")
    print(f"  Storage:                (included)")
    print(f"\nAWS (HA/DR/Burst):")
    print(f"  EKS production:         ${eks_prod:.2f}/mo")
    print(f"  S3 backup (5TB):        ${s3_backup:.2f}/mo")
    print(f"  GPU burst (100hrs):     ${burst_gpu:.2f}/mo")
    print(f"  CloudWatch:             ${monitoring:.2f}/mo")
    print(f"  VPC/NAT:                ${nat:.2f}/mo")
    print(f"  {'─' * 45}")
    print(f"  AWS Subtotal:           ${aws_total:.2f}/mo")
    print(f"\n  TOTAL HYBRID COST:      ${total:.2f}/mo")
    print(f"\nComparison:")
    print(f"  Homelab only:           ${homelab_base:.2f}/mo")
    print(f"  AWS only (on-demand):   $11,294/mo")
    print(f"  AWS only (spot 24/7):   $4,217/mo")
    print(f"  Hybrid (recommended):   ${total:.2f}/mo")
    print()
    return total


def lab_cost(lab_number):
    """Estimate cost for specific lab"""
    lab_costs = {
        1: {"name": "Multi-AZ VPC", "hourly": 0.135, "monthly": 108.55},
        2: {"name": "VPC Peering/TGW", "hourly": 0.05, "monthly": 36.50},
        6: {"name": "EKS Basics", "hourly": 0.10, "monthly": 73.00},
        11: {"name": "EBS Volumes", "hourly": 0.20, "monthly": 146.00},
        16: {"name": "P3 GPU Instances", "hourly": 3.06, "monthly": 2234.00},
        17: {"name": "EKS GPU Nodes", "hourly": 3.50, "monthly": 2555.00},
        23: {"name": "Cost Optimization", "hourly": 0.00, "monthly": 0.00},
    }

    if lab_number in lab_costs:
        lab = lab_costs[lab_number]
        print(f"\nLab {lab_number}: {lab['name']}")
        print(f"  Hourly cost: ${lab['hourly']:.3f}/hr")
        print(f"  If run for 1 hour: ${lab['hourly']:.3f}")
        print(f"  If run 24/7 for month: ${lab['monthly']:.2f}/mo")
        print(f"  If run 8hrs/day for month: ${lab['monthly'] / 3:.2f}/mo")
        print()
    else:
        print(f"\nLab {lab_number} cost data not available")


def main():
    parser = argparse.ArgumentParser(description="AWS SAA Labs Cost Calculator")
    parser.add_argument("--homelab", action="store_true", help="Show homelab TCO")
    parser.add_argument("--aws", action="store_true", help="Show AWS equivalent cost")
    parser.add_argument("--spot", action="store_true", help="Use spot instance pricing")
    parser.add_argument("--hours", type=int, default=24, help="Hours per day (default: 24)")
    parser.add_argument("--hybrid", action="store_true", help="Show hybrid strategy")
    parser.add_argument("--lab", type=int, help="Show cost for specific lab")
    parser.add_argument("--all", action="store_true", help="Show all comparisons")

    args = parser.parse_args()

    if args.all or (not any([args.homelab, args.aws, args.hybrid, args.lab])):
        homelab_cost = homelab_tco()
        aws_cost = aws_equivalent(spot=False, hours_per_day=24)
        aws_spot_cost = aws_equivalent(spot=True, hours_per_day=24)
        hybrid_cost = hybrid_strategy()

        print("=" * 60)
        print("SUMMARY COMPARISON")
        print("=" * 60)
        print(f"  Homelab (yours):        ${homelab_cost:.2f}/mo  ← Most cost-effective for 24/7")
        print(f"  AWS on-demand 24/7:     ${aws_cost:,.2f}/mo  ← 14x more expensive!")
        print(f"  AWS spot 24/7:          ${aws_spot_cost:,.2f}/mo  ← Still 5.3x more")
        print(f"  Hybrid strategy:        ${hybrid_cost:.2f}/mo  ← Best of both worlds")
        print("\nRecommendation: Keep homelab for 24/7 GPU, use AWS for HA/DR/burst")
        print("=" * 60)

    if args.homelab:
        homelab_tco()

    if args.aws:
        aws_equivalent(spot=args.spot, hours_per_day=args.hours)

    if args.hybrid:
        hybrid_strategy()

    if args.lab:
        lab_cost(args.lab)


if __name__ == "__main__":
    main()
