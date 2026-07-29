# Bring Your Own Certificate (BYOC)

If your organization uses an internal Certificate Authority (CA), you can provide your own TLS certificate for the AI Defense ingress endpoint instead of using a self-signed certificate.

## Usage

1. Set `use_custom_certificate = true` in your `terraform.tfvars`.
2. Place your certificate files in this directory (`prerequisites/certificate/`) with the following names:
   - **Public certificate:** `ai-def-cert-public.crt`
   - **Private key:** `ai-def-cert-private.key`
3. Run `terraform apply` as usual.

Terraform will copy your certificate files into the deployment scripts directory. The ingress setup scripts will use your custom certificate instead of generating a self-signed one.

## Requirements

- The certificate must be in PEM format.
- The private key must be unencrypted (no passphrase).
- The certificate's Subject Alternative Names (SANs) should include:
  - The ingress FQDN: `<dns_record_name>.<dns_zone_name>` (e.g., `aid-rte.gruveai.com`)
  - The ingress IP address specified via `ingress_ip`

## File Naming

| File | Expected Name |
|------|---------------|
| Public certificate (PEM) | `ai-def-cert-public.crt` |
| Private key (PEM, unencrypted) | `ai-def-cert-private.key` |

## Security Note

The private key file will be read by Terraform and written to the scripts output directory. Ensure appropriate file permissions are set on this directory and avoid committing private key files to version control.
