# EWB AWS VPC Peering — Project Report

**Student:** [Your name]  
**Batch:** [Your batch]  
**Region:** [Region actually used]  
**Date:** [Date]

## 1. Objective
Build private IPv4 connectivity between two VPCs using VPC peering. Keep both application instances private and use a bastion in VPC A for administration.

## 2. Architecture
VPC A: `10.10.0.0/16`; VPC B: `10.20.0.0/16`.  
Public subnet A: `10.10.1.0/24`; private subnet A: `10.10.2.0/24`; private subnet B: `10.20.1.0/24`.

[Insert your architecture diagram.]

## 3. Resource inventory
| Resource | Name | Actual AWS ID | CIDR/private IP | Status |
|---|---|---|---|---|
| VPC A | ewb-vpc-a | [fill] | 10.10.0.0/16 | [fill] |
| VPC B | ewb-vpc-b | [fill] | 10.20.0.0/16 | [fill] |
| Bastion | ewb-bastion | [fill] | 10.10.1.10 | [fill] |
| App-A | ewb-app-a | [fill] | 10.10.2.10 | [fill] |
| App-B | ewb-app-b | [fill] | 10.20.1.10 | [fill] |
| Peering | ewb-a-b-peer | [fill] | VPC A <-> VPC B | [fill] |

## 4. Route tables
[Insert actual route table screenshots and explain forward and return routes.]

## 5. Security
[Insert actual inbound rules. Explain why SSH is restricted to the administrator/bastion and ICMP to the peer host.]

## 6. Testing
| Test | Expected | Actual result | Evidence |
|---|---|---|---|
| Baseline ping before peering routes | No replies | [not run / result] | [file] |
| App-A -> App-B ping | Replies | [not run / result] | [file] |
| App-B -> App-A ping | Replies | [not run / result] | [file] |
| SSH to App-B through bastion | Shell opens | [not run / result] | [file] |
| Remove ICMP rule | Ping fails | [not run / result] | [file] |
| Restore ICMP rule | Ping recovers | [not run / result] | [file] |

## 7. Learning and troubleshooting
[Explain route symmetry, security groups, bastion ProxyJump, and the observed troubleshooting steps.]

## 8. Cleanup
[List actual resources deleted and attach cleanup evidence.]

## 9. Limitations
[State any AWS account verification or deployment limitation truthfully.]
