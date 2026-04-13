# tf-vmss-azure

Terraform setup for a simple scalable Azure web environment using VM Scale Sets, Load Balancer, and PostgreSQL.

---

## What it deploys
- Azure Virtual Network with 3 subnets (lb / app / db)
- VM Scale Set running Nginx (min 2 instances)
- Azure Load Balancer exposing HTTP (port 80)
- PostgreSQL Flexible Server in private subnet
- NSGs controlling traffic between layers

---

## Traffic flow
Internet → Load Balancer → VMSS (Nginx) → PostgreSQL

---

## Notes
- VMSS uses cloud-init to install Nginx automatically
- Database is not publicly accessible
- Infrastructure is split into modules per component
- State is stored remotely in Azure Blob Storage
- Environments: staging / prod via separate configs
- Outputs the LB IP and the postgresql flexible server FQDN
- Use of locals for multiple subnet creation
- Added Monitoring setup in Azure for VMSS - sends vmss logs and performance metrics (CPU, health, etc.) to Azure Monitor
- Followed the latest Terraform Documentation for Azure Provider

## How to deploy (Github Actions)
CI/CD for infra deployment on each env (.github/workflows)