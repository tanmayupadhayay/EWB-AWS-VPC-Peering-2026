# EWB AWS VPC Peering Project

**Status:** Infrastructure-as-code starter prepared; AWS deployment and connectivity tests are **not yet completed**.

This repository describes the EWB VPC Peering lab:
- VPC A: `10.10.0.0/16`
- VPC B: `10.20.0.0/16`
- Public subnet A: `10.10.1.0/24` (bastion)
- Private subnet A: `10.10.2.0/24` (App-A)
- Private subnet B: `10.20.1.0/24` (App-B)
- VPC peering between A and B

## Important submission integrity note
Do not present planned resources, Terraform configuration, or expected test outcomes as deployed AWS resources. Fill the evidence checklist with your own AWS console screenshots and real command output after access is restored. The AWS account currently has a customer-verification restriction, so no live AWS resources are claimed by this repository.

## Prerequisites
- AWS account with permission to manage VPC, EC2, security groups, route tables and key pairs
- AWS CLI configured with an authorized IAM identity
- Terraform 1.5+
- A key pair created in EC2 (do not commit the `.pem` file)
- Your current public IPv4 address in CIDR `/32`

## Architecture and address plan

| Resource | CIDR / private IP |
|---|---|
| VPC A | `10.10.0.0/16` |
| Public subnet A | `10.10.1.0/24` |
| Bastion | `10.10.1.10` |
| Private subnet A | `10.10.2.0/24` |
| App-A | `10.10.2.10` |
| VPC B | `10.20.0.0/16` |
| Private subnet B | `10.20.1.0/24` |
| App-B | `10.20.1.10` |

## Deploy later, when AWS access is restored

From the `terraform` directory:

```powershell
terraform init
terraform fmt -recursive
terraform validate
terraform plan -var="key_name=YOUR_EC2_KEY_PAIR_NAME" -var="admin_cidr=YOUR_PUBLIC_IP/32"
terraform apply -var="key_name=YOUR_EC2_KEY_PAIR_NAME" -var="admin_cidr=YOUR_PUBLIC_IP/32"
```

Review the plan and displayed AWS charges before applying. The lab provisions EC2 instances and a public IPv4 address, which may incur charges. The Terraform configuration intentionally does not create a NAT Gateway.

After deployment, record outputs:

```powershell
terraform output
```

## Validation plan
The workbook requires actual evidence for:
1. Baseline App-A ping to App-B before peering routes: expected no replies.
2. Forward ping App-A to App-B after routes: expected replies.
3. Reverse ping App-B to App-A after routes: expected replies.
4. SSH to App-B through the bastion using SSH ProxyJump.
5. Confirm App-A and App-B have no public IPv4 addresses.
6. Remove only App-B's inbound ICMP Echo Request rule from App-A, repeat the forward ping (expected failure), restore it, and repeat (expected recovery).

These are acceptance criteria, **not test results**. Record only tests you actually run.

## Repository safety
Never commit:
- `.pem` private keys
- AWS access keys / secret keys
- session tokens
- passwords
- Terraform state files (`*.tfstate`)
- `.terraform/`

See `.gitignore`.
