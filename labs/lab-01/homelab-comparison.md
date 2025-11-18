# Homelab to AWS Comparison: VPC Networking

## Your Physical Homelab Network

```
┌─────────────────────────────────────────────────────┐
│ Internet                                            │
└──────────────────────┬──────────────────────────────┘
                       │
              ┌────────▼────────┐
              │  pfSense/Router │
              │   192.168.1.1   │
              └────────┬────────┘
                       │
          ┌────────────┴────────────┐
          │   Managed Switch        │
          │   25GbE capable         │
          └─┬────┬────┬────┬───┬──┘
            │    │    │    │   │
    ┌───────▼┐ ┌─▼──┐ ┌▼──┐ ┌▼──┐ ┌▼───────┐
    │VLAN 10 │ │VLAN│ │VLAN│ │VLAN│ │VLAN 40│
    │Mgmt    │ │20  │ │30  │ │35 │ │Guest  │
    │.1.x    │ │.2.x│ │.3.x│ │.4.x│ │.5.x   │
    └────────┘ └────┘ └────┘ └───┘ └────────┘
       │         │      │      │       │
    Bastion   K3s   Storage  GPU    Isolated
    hosts     nodes  ZFS/NFS  VMs    network
```

## AWS VPC Equivalent

```
┌─────────────────────────────────────────────────────┐
│ Internet                                            │
└──────────────────────┬──────────────────────────────┘
                       │
              ┌────────▼────────┐
              │ Internet Gateway│
              │  (IGW)          │
              └────────┬────────┘
                       │
              ┌────────▼────────┐
              │    VPC          │
              │  10.0.0.0/16    │
              └─────────────────┘
                       │
    ┌──────────────────┼──────────────────┐
    │                  │                  │
┌───▼────┐     ┌───────▼──────┐   ┌──────▼──────┐
│  AZ-A  │     │    AZ-B      │   │   AZ-C      │
│        │     │              │   │             │
│┌──────┐│     │┌──────┐      │   │┌──────┐     │
││Public││     ││Public│      │   ││Public│     │
││.1.x  ││     ││.2.x  │      │   ││.3.x  │     │
│└──┬───┘│     │└──┬───┘      │   │└──┬───┘     │
│   │NAT │     │   │NAT       │   │   │NAT      │
│┌──▼───┐│     │┌──▼───┐      │   │┌──▼───┐     │
││Private│     ││Private│      │   ││Private│     │
││.10.x ││     ││.11.x │      │   ││.12.x │     │
│└──────┘│     │└──────┘      │   │└──────┘     │
│┌──────┐│     │┌──────┐      │   │┌──────┐     │
││DB    ││     ││DB    │      │   ││DB    │     │
││.20.x ││     ││.21.x │      │   ││.22.x │     │
│└──────┘│     │└──────┘      │   │└──────┘     │
└────────┘     └──────────────┘   └─────────────┘
```

## Component Mapping

### Physical Infrastructure → AWS Services

| Homelab Component | AWS Equivalent | Key Differences |
|------------------|----------------|-----------------|
| **Physical servers** | EC2 instances | Virtual, start/stop on demand |
| **Managed switch** | VPC implicit networking | No physical hardware to manage |
| **pfSense firewall** | Internet Gateway + NAT Gateway | Managed service, HA built-in |
| **Router** | Route Tables | Software-defined routing |
| **VLANs** | Subnets | Logical isolation, same concept |
| **Physical cables** | Virtual networking | No cable management! |
| **Single location** | Multiple AZs | Physical separation across data centers |
| **UPS** | AWS power (99.99% SLA) | Redundant power included |

### Network Segmentation

| Your VLAN | Purpose | AWS Subnet Type | Purpose |
|-----------|---------|-----------------|---------|
| VLAN 10 (192.168.1.x) | Management/Bastion | Public Subnets | Internet-facing resources |
| VLAN 20 (192.168.2.x) | K3s compute nodes | Private Subnets | Backend workloads |
| VLAN 30 (192.168.3.x) | Storage/NFS/ZFS | Database Subnets | Data tier |
| VLAN 35 (192.168.4.x) | GPU workloads | Private Subnets (GPU) | ML/AI workloads |
| VLAN 40 (192.168.5.x) | Guest network | Separate VPC | Isolated environment |

### Routing & NAT

| Homelab | AWS |
|---------|-----|
| pfSense NAT rules for VLAN 20 → Internet | NAT Gateway in Public Subnet |
| Static routes on pfSense | Route Tables per subnet |
| VLAN 10 direct internet (DMZ) | Public subnet with IGW route |
| Inter-VLAN routing on pfSense | VPC implicit routing |
| Port forwarding on pfSense | Security Groups + NACLs |

## Capability Comparison

### What You Gain in AWS

1. **Multiple Availability Zones**
   - Homelab: Single location (single point of failure)
   - AWS: 3 physically separate data centers
   - Impact: Survive entire data center outage

2. **Instant Scaling**
   - Homelab: Buy and rack new hardware (weeks)
   - AWS: Launch new instances (seconds)
   - Impact: Scale for demand, then scale down

3. **No Hardware Management**
   - Homelab: Replace failed drives, troubleshoot NICs, manage cables
   - AWS: AWS handles all hardware
   - Impact: Focus on applications, not infrastructure

4. **Global Reach**
   - Homelab: Single location, high latency for remote users
   - AWS: 30+ regions worldwide
   - Impact: Deploy close to users globally

5. **Managed HA**
   - Homelab: NAT Gateway = Single pfSense (or manual CARP/VRRP HA setup)
   - AWS: NAT Gateways have built-in HA within AZ
   - Impact: Less configuration for redundancy

### What You Lose in AWS

1. **Direct Hardware Access**
   - Homelab: Full control, custom hardware configurations
   - AWS: Abstracted, limited instance types
   - Impact: Can't install custom PCIe cards, specific GPUs

2. **Cost Predictability**
   - Homelab: Fixed monthly cost (electricity)
   - AWS: Variable based on usage, easy to overspend
   - Impact: Must monitor billing carefully

3. **Data Transfer Costs**
   - Homelab: Unlimited bandwidth on your fiber
   - AWS: Pay for data egress ($0.09/GB)
   - Impact: Large data transfers get expensive

4. **Learning Value**
   - Homelab: Hands-on hardware troubleshooting
   - AWS: Less exposure to physical layer
   - Impact: Different skill development

## Configuration Equivalents

### Your Homelab pfSense Config

```
# VLAN 20 NAT rule
nat on wan0 from 192.168.2.0/24 to any -> (wan0)

# Inter-VLAN routing
pass from vlan20 to vlan30 allow
pass from vlan30 to vlan20 allow

# Firewall rule
block in on vlan40 to any
```

### AWS Equivalent

```yaml
# NAT Gateway (automatic NAT)
NatGateway:
  Type: AWS::EC2::NatGateway
  # AWS handles NAT translation automatically

# Inter-subnet routing (automatic within VPC)
# No config needed - VPC routes locally by default

# Network ACL (like firewall rule)
NetworkAcl:
  Type: AWS::EC2::NetworkAcl
  # Block all traffic from database subnet to internet
```

## Common Homelab Scenarios → AWS

### Scenario 1: You SSH to a server in VLAN 20

**Homelab**:
```bash
# From your management VLAN
ssh admin@192.168.2.50
```

**AWS**:
```bash
# Launch bastion in public subnet
# SSH to private instance through bastion
ssh -J ec2-user@bastion.public.ip ec2-user@10.0.10.50

# Or use Systems Manager Session Manager (no bastion needed!)
aws ssm start-session --target i-instanceid
```

### Scenario 2: K3s cluster across 4 nodes in VLAN 20

**Homelab**:
```bash
# All nodes on 192.168.2.0/24
# Direct layer 2 connectivity
# Low latency < 1ms
```

**AWS**:
```bash
# Use EKS (Lab 6) or self-managed K3s
# Nodes spread across 3 AZs for HA
# Slightly higher latency (1-2ms between AZs)
# But survives entire AZ outage
```

### Scenario 3: NFS mount from storage VLAN

**Homelab**:
```bash
# ZFS pool on VLAN 30
mount -t nfs 192.168.3.10:/tank/data /mnt/data
```

**AWS**:
```bash
# Use EFS (Lab 14)
mount -t efs fs-12345678:/ /mnt/efs

# Or FSx for high-performance (Lab 15)
mount -t lustre fs-0123456789abcdef@tcp:/fsx /mnt/fsx
```

### Scenario 4: tcpdump to troubleshoot connectivity

**Homelab**:
```bash
# On your switch or pfSense
tcpdump -i vlan20 host 192.168.2.50
```

**AWS**:
```bash
# VPC Flow Logs (this lab)
aws ec2 describe-flow-logs

# Or use VPC Traffic Mirroring
aws ec2 create-traffic-mirror-session
```

## When to Use Homelab vs AWS

### Use Your Homelab When:
- ✅ Always-on GPU workloads (your case!)
- ✅ Large datasets that don't leave premises (no egress costs)
- ✅ Learning hardware and physical networking
- ✅ Specific hardware requirements (custom GPUs)
- ✅ Predictable, constant workloads
- ✅ Data sovereignty requirements

### Use AWS When:
- ✅ Bursty/variable workloads
- ✅ Need global distribution
- ✅ High availability > 99.9% required
- ✅ Don't want hardware management
- ✅ Quick proof-of-concept/testing
- ✅ Disaster recovery (replicate homelab to cloud)

### Hybrid Approach (Best of Both):
- ✅ Run production workloads in homelab
- ✅ Use AWS for:
  - DR/backup (Lab 21)
  - Burst capacity (Lab 23)
  - Global edge locations (CloudFront)
  - Managed services (RDS, etc.)
- ✅ Connect with Direct Connect (Lab 22)

## IP Addressing Strategy

### Homelab (current):
```
192.168.1.0/24  - Management
192.168.2.0/24  - Compute
192.168.3.0/24  - Storage
192.168.4.0/24  - GPU
192.168.5.0/24  - Guest
```

### AWS (recommended):
```
10.0.0.0/16     - Main VPC
  10.0.1-3.0/24   - Public subnets
  10.0.10-12.0/24 - Private subnets (compute)
  10.0.20-22.0/24 - Database subnets (storage)
  10.0.30-32.0/24 - Reserved for GPU subnets

172.16.0.0/16   - Second VPC (if needed)
```

**Why different ranges?**
- Avoid conflicts when setting up VPN/Direct Connect
- Can route between on-prem and AWS without overlap

## Security Model Differences

| Homelab | AWS |
|---------|-----|
| VLAN isolation | Subnet + Security Group isolation |
| pfSense firewall rules | Security Groups (stateful) |
| pfSense ACLs | Network ACLs (stateless) |
| Physical access control | IAM permissions + MFA |
| Local IDS/IPS | GuardDuty + Inspector |
| Wireshark | VPC Flow Logs + CloudWatch |

## Migration Path: Homelab → AWS

If you wanted to migrate your homelab to AWS:

1. **Week 1**: Deploy VPC (this lab)
2. **Week 2**: Set up Direct Connect or VPN (Lab 22)
3. **Week 3**: Replicate K3s to EKS (Lab 6-7)
4. **Week 4**: Migrate storage to EFS/FSx (Lab 14-15)
5. **Week 5**: Move GPU workloads to P3 instances (Lab 16)
6. **Week 6**: Set up hybrid routing
7. **Week 7**: Cutover, keep homelab as DR

**Total migration time**: ~2 months for careful migration
**Cost during migration**: Running both (~$3,700/mo)
**Post-migration cost**: ~$2,882/mo (vs your $700/mo homelab)

**Verdict**: For your use case (always-on GPU), keep the homelab! But use AWS for burst/DR.

## Conclusion

Your homelab VLAN setup directly maps to AWS VPC subnets. The key differences are:

1. **Physical → Virtual**: Everything is software-defined
2. **Single location → Multi-AZ**: Built-in geographic redundancy
3. **Fixed cost → Variable cost**: Pay for what you use
4. **Hardware management → Service consumption**: Focus on workloads, not infrastructure

This lab recreates your network segmentation in AWS, setting the foundation for running cloud versions of your K3s cluster, GPU workloads, and storage systems in subsequent labs.
