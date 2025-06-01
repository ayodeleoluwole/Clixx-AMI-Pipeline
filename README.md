# CliXX AMI Pipeline


## Overview

This project automates the creation of a custom AWS AMI for the CliXX Retail WordPress application. A Jenkins pipeline orchestrates the full workflow, from a manual approval gate through Packer image build to infrastructure teardown, with Slack notifications at every stage. The resulting AMI is pre-baked with all application dependencies and shared across specified AWS accounts and regions, ready for use in Auto Scaling Groups or launch templates.

---

## Prerequisites

- Jenkins with the following plugins: Slack Notification, AWS Credentials
- Packer >= 1.0.0 installed on the Jenkins agent
- Terraform installed on the Jenkins agent
- An active AWS account with appropriate IAM permissions
- Slack workspace and channel configured for notifications

---

## Pipeline Stages

| Stage | Description |
|---|---|
| **Initial Stage** | Manual approval gate — pipeline waits for confirmation before proceeding |
| **Packer AMI Build** | Dynamically names the AMI using the Jenkins build number, validates and builds the image |
| **Approve Destroy** | Second manual gate — requires explicit approval before teardown |
| **Destroy Infrastructure** | Tears down the Packer build infrastructure via Terraform |

---

## How It Works

1. Jenkins triggers the pipeline and pauses for manual confirmation
2. The AMI name is dynamically set to `stack-ami-{BUILD_NUMBER}` ensuring unique, traceable builds
3. Packer initialises, validates, and builds the AMI from Amazon Linux 2023
4. The provisioner runs `ami_setup.sh` to pre-install all application dependencies into the image
5. Slack notifications are sent at build start, destroy start, and destroy completion
6. A second approval gate prevents accidental infrastructure teardown
7. Terraform destroys the build infrastructure on approval

---

## AMI Setup Script

`ami_setup.sh` runs inside the Packer build environment and bakes the following into the AMI:

- Updates all system packages
- Installs Apache, Git, EFS utils, NFS utils, MariaDB 10.5, and PHP 8.2 (with all WordPress-required extensions)
- Configures `/var/www` permissions and Apache group ownership for `ec2-user`
- Enables `AllowOverride All` in Apache config for WordPress permalink support
- Enables Apache on boot

When an EC2 instance launches from this AMI, all dependencies are already present — no installation delay at runtime.

---

## AMI Configuration

| Setting | Value |
|---|---|
| **Base AMI** | Amazon Linux 2023 |
| **Instance Type** | `t3.small` |
| **Volume Size** | 10 GB (`gp2`) |
| **Region** | `us-east-2` |
| **Shared Accounts** | Configurable via `aws_accounts` variable |
| **Shared Regions** | Configurable via `ami_regions` variable |

---

## Project Structure

```
clixx-ami-pipeline/
├── images/
│   └── image_pkr.hcl       # Packer AMI build template
├── scripts/
│   └── ami_setup.sh        # Provisioning script — baked into the AMI at build time
├── Jenkinsfile             # Jenkins CI/CD pipeline definition
└── README.md
```


## Variables

| Variable | Default | Description |
|---|---|---|
| `aws_source_ami` | `al2023-ami-2023.*` | Base AMI name filter |
| `aws_instance_type` | `t3.small` | Instance type for the Packer build |
| `ami_name` | `ami-stack-50` | Output AMI name (overridden by Jenkins) |
| `aws_region` | `us-east-2` | Build region |
| `aws_accounts` | `["201224549236"]` | AWS accounts the AMI is shared with |
| `ami_regions` | `["us-east-2"]` | Regions the AMI is copied to |

---

## Slack Notifications

The pipeline sends notifications to your configured Slack channel at:
- Packer build start
- Infrastructure destroy start
- Infrastructure destroy completion

Configure your Slack webhook in Jenkins under **Manage Jenkins → Configure System → Slack**.


