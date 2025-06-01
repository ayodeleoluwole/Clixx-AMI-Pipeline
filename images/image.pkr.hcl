packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = ">= 1.0.0"
    }
  }
}



variable "aws_source_ami" {
  default = "al2023-ami-2023.11.20260509.0-kernel-6.1-x86_64"
}

variable "aws_instance_type" {
  default = "t3.small"
}

variable "ami_name" {
  default = "ami-stack-50"
}

variable "component" {
  default = "clixx"
}


variable "aws_accounts" {
  type = list(string)
  # default= ["577701061234","560089993749"]
  default= ["201224549236"]
}

variable "ami_regions" {
  type = list(string)
  default =["us-east-2"]
}

variable "aws_region" {
  default = "us-east-2"
}

data "amazon-ami" "source_ami" {
  filters = {
    name = "${var.aws_source_ami}"
  }
  most_recent = true
  owners      = ["201224549236","amazon"]
  region      = "${var.aws_region}"
}




# locals { timestamp = regex_replace(timestamp(), "[- TZ:]", "") }


# source blocks are generated from your builders; a source can be referenced in
# build blocks. A build block runs provisioners and post-processors on a
# source.


source "amazon-ebs" "amazon_ebs" {
  # assume_role {
  #   role_arn     = "arn:aws:iam::560089993749:role/Engineer"
  # }
  ami_name                = "${var.ami_name}"
  ami_regions             = "${var.ami_regions}"
  ami_users               = "${var.aws_accounts}"
  snapshot_users          = "${var.aws_accounts}"
  encrypt_boot            = false
  instance_type           = "${var.aws_instance_type}"
  launch_block_device_mappings {
    delete_on_termination = true
    device_name           = "/dev/xvda"
    encrypted             = false
    volume_size           = 10
    volume_type           = "gp2"
  }
  region                  = "${var.aws_region}"
  source_ami              = "${data.amazon-ami.source_ami.id}"
  ssh_pty                 = true
  ssh_timeout             = "5m"
  ssh_username            = "ec2-user"
}


# a build block invokes sources and runs provisioning steps on them.
build {
  sources = ["source.amazon-ebs.amazon_ebs"]
  provisioner "shell" {
    script = "../scripts/ami_setup.sh"
    execute_command = "chmod +x {{ .Path }}; sudo bash {{ .Path }}"
  }
}
