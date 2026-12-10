# Secure RDS with SSM Jump Host

[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
![Terraform 1.3+](https://img.shields.io/badge/Terraform_1.3+-844FBA?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-232F3E)

## Overview

This project demonstrates how to deploy a secure PostgreSQL RDS instance in a private VPC, accessible only through a jump host in a public VPC using AWS Systems Manager (SSM). The infrastructure is built using Terraform and follows best practices for modularity, security, and scalability.

## Learning Goals

- Understand how to isolate resources using private and public VPCs
- Configure VPC peering for secure cross-VPC communication
- Deploy an RDS PostgreSQL instance with restricted access
- Use AWS Systems Manager (SSM) to connect to EC2 instances without SSH
- Manage IAM roles, policies, and instance profiles for secure access
- Write modular Terraform code for reusable infrastructure components

## Architecture

- **Private VPC**: Hosts the RDS instance in private subnets with no internet access
- **Public VPC**: Hosts the EC2 jump host with SSM agent and internet access
- **VPC Peering**: Connects the two VPCs for internal communication
- **Security Groups**: Restrict access to RDS from the jump host only
- **IAM Role & Instance Profile**: Allow SSM access to the EC2 instance

## Project Structure
[User] → SSM Session → EC2 Jump Host (Public VPC) → RDS PostgreSQL (Private VPC)

- **Private VPC**: Hosts the RDS instance in private subnets with no internet access
- **Public VPC**: Hosts the EC2 jump host with SSM agent and internet access
- **VPC Peering**: Connects the two VPCs for internal communication
- **Security Groups**: Restrict access to RDS from the jump host only
- **IAM Role & Instance Profile**: Allow SSM access to the EC2 instance

## Project Structure
secure-rds-ssm-jumphost/
├── main/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars         # Optional: environment-specific values
├── modules/
│   ├── private_vpc/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── public_vpc/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── README.md
├── .gitignore
└── versions.tf                 # Terraform provider and version constraints


## Prerequisites

- Terraform v1.3 or higher
- AWS CLI configured with appropriate credentials
- An AWS account with permissions to create VPCs, EC2, RDS, IAM roles, and SSM

## Setup Instructions

1. Clone the repository:
   ```bash
   git clone https://github.com/YOUR_USERNAME/secure-rds-ssm-jumphost.git
   cd secure-rds-ssm-jumphost

2.
- Initialize Terraform:
terraform init
- Review and apply the infrastructure:
terraform plan
terraform apply

3.
- Connect to the jump host using SSM:
aws ssm start-session --target i-xxxxxxxxxxxxxxxxx

Security Highlights
- No public access to RDS or EC2
- EC2 jump host uses SSM for secure access (no SSH)
- IAM roles and policies scoped to least privilege
- VPC peering used for internal communication only

License
This project is open-source and available under the MIT License.

