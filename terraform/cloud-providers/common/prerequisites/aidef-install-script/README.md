# AI Defense Connector Installation Script

This directory is the location for the `aidefense-connector-installation.sh` script downloaded from the Cisco AI Defense console.

## Prerequisites

Before running the Terraform deployment and AI Defense installation scripts, complete the following steps:

### 1. Download the Installation Script

1. Log in to the [Cisco AI Defense console](https://aidefense.cisco.com).
2. Navigate to **Hybrid Connector** > **Deploy Connector**.
3. Download the `aidefense-connector-installation.sh` script.
4. Place the downloaded script in this directory (`prerequisites/aidef-install-script/`).

### 2. Obtain the AI Defense API Key

1. In the Cisco AI Defense console, navigate to **Hybrid Connector** > **Deploy Connector**.
2. Copy the **API Key** provided for your hybrid connector deployment.
3. Keep the API key out of Terraform variables and state. When you run the generated install script, either export it for that shell session or enter it when prompted:
   ```bash
   export APIKEY="your-api-key-here"
   ```

### 3. Verify Cloud Provider Authentication

Ensure you are authenticated to your target cloud provider:

- **AWS:** Run `aws sts get-caller-identity` to verify credentials.
- **Azure:** Run `az account show` to verify your active subscription.
- **GCP:** Run `gcloud auth application-default print-access-token` to verify credentials.

### 4. Review Terraform Variables

1. Copy `terraform.tfvars.example` to `terraform.tfvars` in your deployment directory.
2. Update the variables for your target cloud provider (region, GPU model, network settings, etc.).
3. Keep the AI Defense API key available for runtime use as `APIKEY`, or enter it when the generated install script prompts.

### 5. Custom TLS Certificate (Optional)

If your organization uses an internal Certificate Authority, place your certificate files in `prerequisites/certificate/`:
- `ai-def-cert-public.crt` — Public certificate (PEM format)
- `ai-def-cert-private.key` — Private key (PEM format, unencrypted)

Set `use_custom_certificate = true` in your `terraform.tfvars`.

## Deployment Order

After completing the prerequisites above:

1. Run `terraform init` and `terraform apply` to deploy cloud infrastructure.
2. Terraform will generate deployment scripts in the `scripts/<provider>/` directory.
3. Run the combined installation script (e.g., `script-eks-ai-def-combined.sh`) to complete the AI Defense Hybrid Connector installation.
