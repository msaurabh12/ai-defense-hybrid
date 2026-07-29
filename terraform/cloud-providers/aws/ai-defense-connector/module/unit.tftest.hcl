mock_provider "aws" {
  mock_resource "aws_eks_cluster" {
    defaults = {
      name     = "aifw-test-eks"
      endpoint = "https://eks.example.com"
      certificate_authority = [{
        data = "test-ca"
      }]
      identity = [{
        oidc = [{
          issuer = "https://oidc.eks.us-west-2.amazonaws.com/id/UNITTEST"
        }]
      }]
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn  = "arn:aws:iam::123456789012:role/aifw-test-role"
      name = "aifw-test-role"
    }
  }

  mock_resource "aws_iam_policy" {
    defaults = {
      arn = "arn:aws:iam::123456789012:policy/aifw-test-policy"
    }
  }

  mock_resource "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::123456789012:oidc-provider/oidc.eks.us-west-2.amazonaws.com/id/UNITTEST"
      url = "https://oidc.eks.us-west-2.amazonaws.com/id/UNITTEST"
    }
  }

  mock_resource "aws_route53_zone" {
    defaults = {
      zone_id = "Z1234567890"
    }
  }

  mock_resource "aws_security_group" {
    defaults = {
      id = "sg-1234567890"
    }
  }
}

mock_provider "http" {
  mock_data "http" {
    defaults = {
      response_body = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

mock_provider "local" {}
mock_provider "random" {
  mock_resource "random_pet" {
    defaults = {
      id = "aifw-test-eks"
    }
  }
}
mock_provider "tls" {
  mock_data "tls_certificate" {
    defaults = {
      certificates = [{
        sha1_fingerprint = "0123456789abcdef0123456789abcdef01234567"
      }]
    }
  }
}

run "unit_plan_generated_assets" {
  command = plan

  variables {
    name_prefix                 = "aifw-test"
    vpc_cidr                    = "10.200.0.0/16"
    subnet_netmask              = 24
    gpu_node_pool_name          = "gpu"
    gpu_node_count              = 2
    ingress_ip                  = "10.200.3.100"
    dns_zone_name               = "gruveai.com"
    dns_record_name             = "aid-rte"
    dns_record_ttl              = 300
    tags                        = { Jira_id = "AIFW-21625" }
    aws_region                  = "us-west-2"
    gpu_model                   = "H100"
    eks_master_authorized_cidrs = ["10.0.0.0/8"]
    use_existing_dns_zone       = false
    use_existing_network        = false
    use_custom_certificate      = false
  }

  override_module {
    target = module.vpc
    outputs = {
      vpc = {
        id = "vpc-1234567890"
      }
      vpc_subnets = [
        [
          { id = "subnet-public-1" },
          { id = "subnet-public-2" },
        ],
        [
          { id = "subnet-private-1" },
          { id = "subnet-private-2" },
        ],
      ]
    }
  }

  assert {
    condition     = local.resolved_gpu_instance_type == "p5.48xlarge"
    error_message = "Expected H100 to resolve to the pinned p5.48xlarge instance type."
  }

  assert {
    condition     = aws_eks_node_group.gpu.scaling_config[0].desired_size == 2
    error_message = "Expected the GPU node group desired size to follow gpu_node_count."
  }

  assert {
    condition     = yamldecode(file("${path.module}/files/aid-kserve-values.yaml")).kserve.enabled == true
    error_message = "Expected KServe values to use the correctly spelled enabled key."
  }

  assert {
    condition     = yamldecode(file("${path.module}/files/aid-kserve-values.yaml")).kserve.controller.gateway.disableIngressCreation == true
    error_message = "Expected KServe values to disable ingress creation with the correctly spelled key."
  }

  assert {
    condition = strcontains(templatefile("${path.module}/templates/script-eks-alb.sh.tftpl", {
      alb_controller_role_arn = "arn:aws:iam::123456789012:role/aifw-test-alb"
      aws_region              = "us-west-2"
      aws_vpc                 = "vpc-1234567890"
      eks_cluster             = "aifw-test-eks"
      }), "print_info()") && strcontains(templatefile("${path.module}/templates/script-eks-alb.sh.tftpl", {
      alb_controller_role_arn = "arn:aws:iam::123456789012:role/aifw-test-alb"
      aws_region              = "us-west-2"
      aws_vpc                 = "vpc-1234567890"
      eks_cluster             = "aifw-test-eks"
    }), "set -e")
    error_message = "Expected the ALB install script to define print_info and fail fast."
  }

  assert {
    condition = strcontains(templatefile("${path.module}/files/otel-collector-values-aws.yaml", {
      aws_region = "us-west-2"
    }), "region: us-west-2")
    error_message = "Expected AWS OTel values to render the selected AWS region."
  }

  assert {
    condition = (
      strcontains(templatefile("${path.module}/templates/script-eks-ai-def-install.sh.tftpl", {
        install_script_dir = "/tmp/aidef-install-script"
      }), "read -rsp \"AI Defense API key: \" APIKEY") &&
      !strcontains(templatefile("${path.module}/templates/script-eks-ai-def-install.sh.tftpl", {
        install_script_dir = "/tmp/aidef-install-script"
      }), "aidef_api_key") &&
      !strcontains(templatefile("${path.module}/templates/script-eks-ai-def-install.sh.tftpl", {
        install_script_dir = "/tmp/aidef-install-script"
      }), "Insert AI Def")
    )
    error_message = "Expected the install script to request APIKEY at runtime without embedding Terraform secret values."
  }
}
