<div align="center">

# 🏗️ ShopSphere Infrastructure

### AWS Infrastructure as Code · Terraform · VPC · EKS · IAM · ECR

Terraform-managed AWS infrastructure for the ShopSphere platform. This repository uses reusable modules to define networking, Kubernetes infrastructure, IAM permissions, and container registry resources, with remote Terraform state stored in Amazon S3.

<p>
  <img src="https://img.shields.io/badge/Terraform-Infrastructure_as_Code-7B42BC?style=for-the-badge&logo=terraform&logoColor=white" alt="Terraform">
  <img src="https://img.shields.io/badge/AWS-Cloud-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white" alt="AWS">
  <img src="https://img.shields.io/badge/Amazon_EKS-Kubernetes-326CE5?style=for-the-badge&logo=amazoneks&logoColor=white" alt="Amazon EKS">
  <img src="https://img.shields.io/badge/Amazon_VPC-Networking-8C4FFF?style=for-the-badge&logo=amazonaws&logoColor=white" alt="Amazon VPC">
  <img src="https://img.shields.io/badge/Amazon_S3-Remote_State-569A31?style=for-the-badge&logo=amazons3&logoColor=white" alt="Amazon S3">
</p>

[Application Repository](https://github.com/malay-ranjan-panigrahi/shopsphere) ·
[Infrastructure Repository](https://github.com/malay-ranjan-panigrahi/shopsphere-infra) ·
[GitOps Repository](https://github.com/malay-ranjan-panigrahi/shopsphere-gitops)

</div>

---

## 📚 Table of Contents

- [🔎 Overview](#-overview)
- [🏛️ Infrastructure Architecture](#️-infrastructure-architecture)
- [🧰 Technology Stack](#-technology-stack)
- [🗂️ Repository Structure](#️-repository-structure)
- [🧩 Terraform Modules](#-terraform-modules)
- [🌐 VPC and Networking](#-vpc-and-networking)
- [☸️ Amazon EKS](#️-amazon-eks)
- [🔐 IAM and Access](#-iam-and-access)
- [📦 Container Registry](#-container-registry)
- [🗄️ Remote State Management](#️-remote-state-management)
- [🚀 Terraform Workflow](#-terraform-workflow)
- [📤 Outputs](#-outputs)
- [🔒 Security and Cost Considerations](#-security-and-cost-considerations)
- [🛠️ Troubleshooting](#️-troubleshooting)
- [👤 Maintainer](#-maintainer)

---

## 🔎 Overview

The **ShopSphere Infrastructure** repository defines AWS infrastructure using Terraform.

The configuration is organized into reusable modules and a development environment:

| Component            | Responsibility                                                           |
| :------------------- | :----------------------------------------------------------------------- |
| VPC module           | VPC, public subnets, Internet Gateway, and public routing                |
| EKS module           | Managed Kubernetes control plane, worker node group, and cluster add-ons |
| IAM module           | IAM roles and policies for EKS and worker nodes                          |
| ECR module           | Amazon ECR Public repositories for backend and frontend images           |
| Dev environment      | Composes the modules and supplies development configuration              |
| S3 backend bootstrap | Creates and configures the S3 bucket used for Terraform remote state     |

The infrastructure repository is separate from the application source and Kubernetes GitOps configuration. This allows infrastructure changes to be planned and reviewed independently.

> [!IMPORTANT]
> This README documents the Terraform configuration in this repository. It does not claim that all resources are currently deployed or active in AWS. Always inspect the current Terraform plan and AWS environment before making infrastructure changes.

---

## 🏛️ Infrastructure Architecture

The development configuration describes the following high-level architecture:

```mermaid
flowchart TD
    TF[Terraform]
    TF --> VPC[Amazon VPC]
    TF --> IAM[IAM Roles and Policies]
    TF --> EKS[Amazon EKS]
    TF --> ECR[Amazon ECR Public]

    VPC --> SUBNETS[Public Subnets<br/>eu-north-1a and eu-north-1b]
    SUBNETS --> IGW[Internet Gateway]
    SUBNETS --> EKS

    IAM --> EKS
    EKS --> CP[EKS Control Plane]
    EKS --> NG[Managed Node Group]
    EKS --> ADDONS[EKS Managed Add-ons]

    S3[Amazon S3<br/>Terraform Remote State] --> TF
```

### Development environment summary

| Setting              | Configured value                |
| :------------------- | :------------------------------ |
| Environment          | `dev`                           |
| AWS region           | `eu-north-1`                    |
| Project name         | `shopsphere-dev`                |
| VPC CIDR             | `10.0.0.0/16`                   |
| Availability Zones   | `eu-north-1a`, `eu-north-1b`    |
| Public subnet CIDRs  | `10.0.1.0/24`, `10.0.2.0/24`    |
| EKS cluster name     | `shopsphere-dev-cluster`        |
| Kubernetes version   | `1.36`                          |
| Worker instance type | `t3.small`                      |
| Node group capacity  | 2 desired, 2 minimum, 2 maximum |
| Worker capacity type | `ON_DEMAND`                     |

These values are taken from `environments/dev/main.tf`.

---

## 🧰 Technology Stack

| Area                     | Technology                                          |
| :----------------------- | :-------------------------------------------------- |
| Infrastructure as Code   | Terraform                                           |
| Cloud provider           | Amazon Web Services                                 |
| Terraform provider       | `hashicorp/aws` (`~> 6.0`)                          |
| Networking               | Amazon VPC, Subnets, Internet Gateway, Route Tables |
| Kubernetes service       | Amazon EKS                                          |
| Worker compute           | EKS Managed Node Group / EC2                        |
| Identity and permissions | AWS IAM                                             |
| Container registry       | Amazon ECR Public                                   |
| Terraform state          | Amazon S3                                           |
| State locking            | Terraform S3 backend lockfile                       |

---

## 🗂️ Repository Structure

```text
shopsphere-infra/
├── bootstrap/
│   └── s3-backend/
│       ├── main.tf
│       └── .terraform.lock.hcl
│
├── environments/
│   └── dev/
│       ├── main.tf
│       ├── outputs.tf
│       └── .terraform.lock.hcl
│
├── modules/
│   ├── ecr/
│   │   ├── main.tf
│   │   └── outputs.tf
│   │
│   ├── eks/
│   │   ├── main.tf
│   │   ├── addons.tf
│   │   ├── oidc.tf
│   │   ├── ebs-csi-iam.tf
│   │   ├── load-balancer-controller-iam.tf
│   │   ├── aws-load-balancer-controller-policy.json
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── iam/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── vpc/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
└── .gitignore
```

Generated Terraform directories, state files, and plan files are intentionally excluded from the repository structure above.

---

## 🧩 Terraform Modules

### 1. VPC module

Location:

```text
modules/vpc/
```

The VPC module defines:

- One VPC using the configured CIDR block
- DNS support and DNS hostnames
- Two public subnets across the configured Availability Zones
- An Internet Gateway
- A public route table with a default route to the Internet Gateway
- Route table associations for the public subnets

The public subnets include Kubernetes-related tags for load balancer subnet discovery.

### 2. EKS module

Location:

```text
modules/eks/
```

The EKS module defines:

- Managed Amazon EKS control plane
- Managed EC2 worker node group
- Cluster endpoint access configuration
- EKS managed add-ons
- OIDC and IAM integration resources
- IAM configuration for EBS CSI and AWS Load Balancer Controller integrations

The cluster configuration enables both private and public API endpoint access. Public API access is restricted in the Terraform configuration to a single IPv4 CIDR.

The configured EKS managed add-ons include:

| Add-on             | Purpose                                       |
| :----------------- | :-------------------------------------------- |
| VPC CNI            | Pod networking                                |
| CoreDNS            | Kubernetes service discovery                  |
| kube-proxy         | Kubernetes Service networking                 |
| AWS EBS CSI driver | Persistent volume integration with Amazon EBS |

### 3. IAM module

Location:

```text
modules/iam/
```

The IAM module creates roles used by the EKS control plane and worker nodes.

The worker node role has AWS-managed policy attachments for:

- `AmazonEKSWorkerNodePolicy`
- `AmazonEKS_CNI_Policy`
- `AmazonEC2ContainerRegistryReadOnly`

The cluster role has the `AmazonEKSClusterPolicy` attachment.

### 4. ECR module

Location:

```text
modules/ecr/
```

The ECR module defines two Amazon ECR Public repositories:

| Repository            | Purpose                   |
| :-------------------- | :------------------------ |
| `shopsphere-backend`  | Backend container images  |
| `shopsphere-frontend` | Frontend container images |

The module uses the aliased AWS provider configured for `us-east-1`, as required by the ECR Public management API.

> The Terraform configuration describes these repositories as managed resources. If a repository was deleted outside Terraform, review the Terraform plan and reconcile the state before attempting to recreate or manage it. Do not run `apply` simply because the resource is defined in code.

---

## 🌐 VPC and Networking

The development environment configures:

| Network resource     | Configuration                            |
| :------------------- | :--------------------------------------- |
| VPC CIDR             | `10.0.0.0/16`                            |
| Public subnet 1      | `10.0.1.0/24` in `eu-north-1a`           |
| Public subnet 2      | `10.0.2.0/24` in `eu-north-1b`           |
| Internet Gateway     | Attached to the VPC                      |
| Public route         | `0.0.0.0/0` through the Internet Gateway |
| Public IP assignment | Enabled on public subnet launch          |

The EKS cluster is configured to use the public subnet IDs supplied by the VPC module.

> [!WARNING]
> The current development configuration uses public subnets for the EKS node group. This is a development-oriented topology, not a recommendation for a production network. A production design should assess private worker subnets, NAT or controlled egress, ingress architecture, and network segmentation.

---

## ☸️ Amazon EKS

The development environment configures:

| Setting            | Value                    |
| :----------------- | :----------------------- |
| Cluster            | `shopsphere-dev-cluster` |
| Kubernetes version | `1.36`                   |
| Node instance type | `t3.small`               |
| Capacity type      | `ON_DEMAND`              |
| Desired nodes      | 2                        |
| Minimum nodes      | 2                        |
| Maximum nodes      | 2                        |
| Node root disk     | 20 GiB                   |
| API private access | Enabled                  |
| API public access  | Enabled, CIDR-restricted |

The EKS cluster uses IAM roles supplied by the IAM module. The managed node group is attached to the subnet IDs supplied by the VPC module.

The EKS module also defines managed add-ons for cluster networking, DNS, service networking, and EBS storage integration.

---

## 🔐 IAM and Access

IAM resources are separated into a dedicated module to keep role definitions and policy attachments reusable.

The EKS module also contains IAM integration resources for:

- EKS OIDC provider configuration
- EBS CSI driver service-account role
- AWS Load Balancer Controller service-account role and policy

### API access restriction

The EKS module currently sets a single public API access CIDR in its configuration. This is a source-controlled network restriction and must be reviewed if the administrator's public IP changes.

Do not broaden the public API CIDR to `0.0.0.0/0` as a troubleshooting shortcut.

---

## 📦 Container Registry

The ECR module configures two ECR Public repositories:

```text
shopsphere-backend
shopsphere-frontend
```

The development environment passes an aliased AWS provider configured for `us-east-1` to the ECR module.

The EKS worker role includes the AWS-managed ECR read-only policy. Jenkins image publication is configured separately in the application repository's Jenkinsfile.

Repository configuration in Terraform and image publication in Jenkins are separate responsibilities:

- Terraform manages registry repository resources.
- Jenkins builds, scans, tags, and pushes container images when its registry dependencies and credentials are available.
- The GitOps repository records the image references consumed by Kubernetes.

---

## 🗄️ Remote State Management

The development environment uses an Amazon S3 backend.

| Backend setting | Configured value                          |
| :-------------- | :---------------------------------------- |
| Bucket          | `shopsphere-terraform-state-612601323333` |
| State key       | `shopsphere/dev/terraform.tfstate`        |
| Region          | `eu-north-1`                              |
| Encryption      | Enabled                                   |
| Locking         | S3 lockfile enabled                       |
| AWS profile     | `shopsphere-terraform`                    |

The bootstrap configuration defines the S3 bucket with:

- Bucket-owner-enforced object ownership
- Versioning enabled
- Server-side encryption using AES256
- Public access blocked
- `prevent_destroy` lifecycle protection

The S3 bucket is created by the separate bootstrap configuration so that the development environment can use it as a remote backend.

> [!IMPORTANT]
> Terraform state can contain sensitive infrastructure data. Never commit state files, state backups, or saved plan files to Git. Restrict access to the state bucket and use a dedicated AWS identity with only the required permissions.

---

## 🚀 Terraform Workflow

### Prerequisites

Install and configure:

- Terraform `>= 1.5.0`
- AWS CLI
- AWS credentials with the permissions required by the configuration
- An AWS CLI profile named `shopsphere-terraform`, as referenced by the current Terraform configuration

Configure the AWS profile securely on your workstation. Do not commit local AWS credentials.

### 1. Clone the repository

```bash
git clone https://github.com/malay-ranjan-panigrahi/shopsphere-infra.git
cd shopsphere-infra
```

### 2. Bootstrap the remote state bucket

The bootstrap directory creates the S3 bucket used by the development backend.

```bash
cd bootstrap/s3-backend

terraform init
terraform fmt -check
terraform validate
terraform plan
```

Review the plan before creating the backend bucket:

```bash
terraform apply
```

Run `apply` only when you intentionally need to create or reconcile the backend bucket and have reviewed the proposed changes.

### 3. Initialize the development environment

After the backend bucket exists, initialize the development configuration:

```bash
cd ../../environments/dev

terraform init
```

If migrating an existing local state into the configured remote backend, use Terraform's backend migration workflow deliberately and follow the prompts. Do not delete local state as a substitute for migration.

### 4. Format and validate

```bash
terraform fmt -check -recursive
terraform validate
```

### 5. Review the execution plan

```bash
terraform plan -out=shopsphere-dev.tfplan
```

Inspect the plan before applying it. The plan may create, update, replace, or destroy AWS resources depending on the current state and actual AWS environment.

### 6. Apply reviewed changes

```bash
terraform apply shopsphere-dev.tfplan
```

Only apply a saved plan after reviewing its actions and confirming that they are intended.

### 7. View outputs

```bash
terraform output
```

The development environment exports VPC, subnet, EKS, node group, and ECR repository outputs.

### 8. Destroy resources only when intentionally required

Destroying infrastructure can cause service interruption and data loss. Review the destroy plan and confirm the target environment before proceeding.

```bash
terraform plan -destroy
```

Do not run `terraform destroy` as a routine cleanup command. The remote state bucket has `prevent_destroy` protection in its bootstrap configuration.

---

## 📤 Outputs

The development environment defines these outputs:

| Output                 | Description                        |
| :--------------------- | :--------------------------------- |
| `vpc_id`               | ShopSphere development VPC ID      |
| `public_subnet_ids`    | Public subnet IDs                  |
| `eks_cluster_name`     | EKS cluster name                   |
| `eks_cluster_endpoint` | EKS API endpoint                   |
| `eks_node_group_arn`   | Managed node group ARN             |
| `backend_ecr_uri`      | Backend ECR Public repository URI  |
| `frontend_ecr_uri`     | Frontend ECR Public repository URI |

Retrieve all outputs:

```bash
terraform output
```

---

## 🔒 Security and Cost Considerations

### Security

- Never commit AWS access keys, secret keys, or session tokens.
- Never commit Terraform state, state backups, or saved plan files.
- Keep the S3 state bucket private and encrypted.
- Restrict access to the Terraform state bucket using least-privilege IAM policies.
- Keep the EKS public API endpoint restricted to trusted source CIDRs.
- Review IAM permissions and service-account roles.
- Review Terraform plans before applying infrastructure changes.
- Use secure secret-management mechanisms for application and cluster credentials.

### Cost

AWS resources such as EKS control planes, EC2 worker nodes, EBS volumes, load balancers, public IPv4 addresses, and data transfer can incur charges.

The development configuration specifies two `t3.small` worker nodes and an EKS cluster. Actual cost depends on region, runtime, storage, traffic, and other deployed resources.

Review current AWS pricing and billing before provisioning or leaving resources running. Do not assume that a resource is free merely because it is used for development.

---

## 🛠️ Troubleshooting

<details>
<summary><strong>Terraform cannot find the AWS profile</strong></summary>

The configuration references the profile `shopsphere-terraform`.

Confirm that the profile is configured in your local AWS CLI credentials and config files. Do not paste credentials into Terraform source files.

</details>

<details>
<summary><strong>Terraform backend initialization fails</strong></summary>

Confirm that the S3 backend bucket exists, the configured region and state key are correct, and the AWS identity has the required S3 and lockfile permissions.

</details>

<details>
<summary><strong>Terraform reports state locking errors</strong></summary>

Do not manually delete lock objects while another Terraform operation may be running. Confirm that no active operation is using the state, then follow Terraform's state-lock recovery guidance.

</details>

<details>
<summary><strong>EKS public API access is denied</strong></summary>

The EKS module restricts public API access to a specific IPv4 CIDR. Confirm that the current client public IP is allowed by the cluster configuration before changing access rules.

</details>

<details>
<summary><strong>Terraform plans to recreate an ECR repository</strong></summary>

Compare the Terraform state with the actual AWS repository. If the repository was deleted outside Terraform, decide whether it should be intentionally recreated or whether the configuration/state should be reconciled. Do not apply a recreation plan unless that is the intended action.

</details>

---

## 👤 Maintainer

<div align="center">

**Malay Ranjan Panigrahi**

[GitHub Profile](https://github.com/malay-ranjan-panigrahi) ·
[ShopSphere Application](https://github.com/malay-ranjan-panigrahi/shopsphere) ·
[ShopSphere GitOps](https://github.com/malay-ranjan-panigrahi/shopsphere-gitops)

<br>

_Infrastructure as Code · AWS · Terraform · Amazon EKS_

</div>
