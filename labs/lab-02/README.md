# Lab 2: VPC Peering and Transit Gateway

## Overview
Connect multiple VPCs like you connect different physical networks in your homelab.

**Homelab Equivalent**: Connecting multiple networks/VLANs via your router, or connecting to a friend's homelab

**Time**: 30 minutes | **Cost**: ~$0.05/hour

## What You'll Build

- 3 VPCs (Production, Development, Shared Services)
- VPC Peering connections between them
- Transit Gateway as central hub (like your core router)
- Route tables for inter-VPC communication

## Homelab Comparison

| Homelab | AWS |
|---------|-----|
| Multiple physical networks | Multiple VPCs |
| Router connecting networks | Transit Gateway |
| Direct cable between switches | VPC Peering |
| Static routes between networks | Route table propagation |

## Key Concepts

- **VPC Peering**: Direct connection between two VPCs (not transitive)
- **Transit Gateway**: Central hub for connecting multiple VPCs (transitive routing)
- **Cost**: Peering = free (data transfer charges), TGW = $0.05/hour + data

## SAA Exam Tips

- VPC Peering is NOT transitive (A↔B, B↔C doesn't mean A↔C)
- Transit Gateway IS transitive (solves the peering mesh problem)
- Can peer VPCs across regions (Inter-Region Peering)
- CIDRs cannot overlap between peered VPCs

See files for deployment instructions.
