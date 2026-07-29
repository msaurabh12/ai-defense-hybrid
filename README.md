# AI Defense Hybrid – Infrastructure Templates

This repository contains infrastructure templates to help customers deploy Cisco AI Defense hybrid deployments across multiple cloud providers.

The templates are provided as examples and starting points. You should review and adapt them to match your own security, compliance, and operational requirements.

## Contents

- `terraform/cloud-providers/` — Terraform modules and examples for deploying the AI Defense Hybrid Connector on the supported cloud providers.
  - `aws/` — AWS (EKS) AI Defense connector module, internal EKS platform stack, and shared AWS submodules.
  - `azure/` — Azure (AKS) AI Defense connector module and a standalone AKS reference stack.
  - `gcp/` — GCP (GKE) AI Defense connector module.
  - `rosa/` — Red Hat OpenShift on AWS (ROSA) cluster module and deployment.
  - `common/` — Shared prerequisites (TLS certs, installer script, SSH keys), multi-cloud examples, and Terraform Cloud workspace manager.
- `aws-eks/` — EKS-related configuration and IAM policies (including Bedrock assume-role policies) to support AI Defense workloads.
- `charts/` — Helm charts published with this repository.
- `docs/` — Reference documentation, including Kubernetes Gateway API deployment guides.

## Usage

1. Review each template and parameter.
2. Adjust resource names, ARNs, regions, and account IDs as needed.
3. Apply using your preferred tooling (e.g. `kubectl`, Terraform, CloudFormation, or CI/CD pipelines).

See [`terraform/cloud-providers/README.md`](terraform/cloud-providers/README.md) for detailed module usage, provider-specific examples, and deployment instructions.

## License

This project is licensed under the Apache License 2.0. See the [LICENSE](LICENSE) file for details.
