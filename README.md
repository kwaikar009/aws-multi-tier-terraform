# Secure Multi-Tier AWS Infrastructure with Terraform

Production-grade 3-tier infrastructure on AWS, built with Terraform — featuring network isolation, least-privilege security groups, and a private RDS database tier behind a public-facing Application Load Balancer.

> **Live deployment:** 34 AWS resources provisioned in a single `terraform apply` across `us-east-1a` and `us-east-1b`.

---

## Architecture

```
Internet
    │
    ▼
Application Load Balancer          (public-web-alb · us-east-1a + us-east-1b)
    │
    ├──── Web Server 1 · 10.0.3.25   (us-east-1a · private)
    └──── Web Server 2 · 10.0.4.211  (us-east-1b · private)
                │
                ▼
         Amazon RDS MySQL            (app_database · us-east-1a · private)
```

**VPC:** `main` — `10.0.0.0/16` across 6 subnets in two Availability Zones. Outbound internet access for private instances is routed through a NAT Gateway with an Elastic IP, keeping all EC2 and RDS resources unreachable from the public internet.

| Subnet | CIDR | AZ | Type |
|---|---|---|---|
| main_pub_subnet1 | 10.0.1.0/24 | us-east-1a | Public |
| main_pub_subnet2 | 10.0.2.0/24 | us-east-1b | Public |
| main_pri_web_subnet1 | 10.0.3.0/24 | us-east-1a | Private – web tier |
| main_pri_web_subnet2 | 10.0.4.0/24 | us-east-1b | Private – web tier |
| main_pri_db_subnet1 | 10.0.5.0/24 | us-east-1a | Private – database |
| main_pri_db_subnet2 | 10.0.6.0/24 | us-east-1b | Private – database |

---

## Screenshots

### VPC Resource Map
Six subnets, three route tables, Internet Gateway, and NAT Gateway — all provisioned and connected automatically by Terraform.

![VPC Resource Map](screenshots/vpc_resource_map.png)

---

### Terraform Apply — 34 Resources Deployed
Complete infrastructure provisioned in a single command, zero manual console steps. Outputs include the ALB DNS, private server IPs, and VPC ID.

![Terraform Apply Success](screenshots/terraform_apply_success.png)

```
Apply complete! Resources: 34 added, 0 changed, 0 destroyed.

Outputs:
load_balancer_dns       = "http://public-web-alb-1511730246.us-east-1.elb.amazonaws.com"
private_web_server1_ip  = "10.0.3.25"
private_web_server2_ip  = "10.0.4.211"
vpc_id                  = "vpc-05e9d15f7ceccecaf"
```

---

### ALB Serving Live Traffic
The Application Load Balancer successfully routes traffic to the web tier. The EC2 instances return a response confirming the environment and tier.

![ALB Success Page](screenshots/alb_success_page.png)

---

### Target Group — Both Instances Healthy
Both EC2 instances registered in `pub-alb-tg`, one per Availability Zone, with health checks passing on port 80.

![Healthy Target Group](screenshots/healthy_target_group.png)

---

### RDS — Private and Not Publicly Accessible
The MySQL database (`app_database`) is deployed into `rds-private-subnet-group` with `Publicly accessible: No`, accessible only from the EC2 security group on port 3306.

![RDS Attributes](screenshots/rds_attributes.png)

---

## Security Design

The architecture enforces a strict least-privilege model at every layer.

**Network isolation**

- Only the ALB is internet-facing — EC2 and RDS have no public IP or direct internet route
- Application servers live in private subnets; the database tier is fully isolated in dedicated private DB subnets
- RDS internet access gateway is **disabled** and `Publicly accessible` is set to **No**

**Security group chain**

| Layer | Inbound allowed from | Port |
|---|---|---|
| ALB | `0.0.0.0/0` (internet) | 80 |
| EC2 – web tier | ALB Security Group only | 80 |
| RDS – database tier | EC2 Security Group only | 3306 |

---

## Infrastructure

**AWS resources provisioned (34 total)**

- VPC (`10.0.0.0/16`) with 6 subnets across two Availability Zones
- Internet Gateway (`main_igw`) and NAT Gateway (`main_nat_gw`) with Elastic IP
- Route tables: `main-pub-route-table`, `main-pri-route-table`, `rtb-0219535c26313dea1`
- Security Groups: ALB, web tier EC2, database (`dbserver-security-group`)
- 2× EC2 instances running Nginx (Ubuntu 24.04), one per AZ
- Application Load Balancer (`public-web-alb`) with target group `pub-alb-tg`
- Amazon RDS for MySQL (`app_database`) in `rds-private-subnet-group`

**Terraform highlights**

- Fully declarative Infrastructure as Code — no manual console steps
- Reusable variable definitions for easy environment customisation
- Dependency-aware resource graph ensures correct provisioning order
- Modular structure designed for extension

---

## Deployment

**Prerequisites:** Terraform ≥ 1.0, AWS CLI configured with appropriate credentials.

```bash
# 1. Clone the repository
git clone <your-repo-url>
cd multi_tier_arc

# 2. Initialise Terraform
terraform init

# 3. Review the execution plan
terraform plan

# 4. Deploy
terraform apply --auto-approve
```

After a successful apply, Terraform outputs the ALB DNS endpoint:

```
load_balancer_dns = "http://public-web-alb-1511730246.us-east-1.elb.amazonaws.com"
```

Open that URL in a browser to verify the Nginx response.

**To destroy all resources:**

```bash
terraform destroy --auto-approve
```

---

## Roadmap

| Area | Planned improvements |
|---|---|
| **State management** | S3 backend + DynamoDB state locking |
| **Scalability** | Auto Scaling Groups with Launch Templates and dynamic scaling policies |
| **Security** | AWS WAF, HTTPS via ACM, tightened IAM roles |
| **Observability** | CloudWatch alarms, centralized logging |
| **CI/CD** | GitHub Actions pipeline for `plan` on PR and `apply` on merge |

---

## Skills Demonstrated

AWS Networking · Terraform Automation · Infrastructure as Code · Secure Cloud Architecture · Multi-Tier Design · High Availability · Linux Server Provisioning · Security Group Architecture

---

## About

This project demonstrates the infrastructure provisioning, networking, and security patterns common in production AWS environments. It is intended to showcase practical DevOps and Cloud Engineering skills — including secure network design, automation, and scalable architecture — in a hands-on, deployable form.
