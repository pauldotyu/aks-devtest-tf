> [!NOTE]
> This code was generated with the help of GitHub Copilot Agent in VS Code using the GPT-5 (preview) model and [Terraform MCP server](https://developer.hashicorp.com/terraform/docs/tools/mcp-server).
> An image of the AKS preset configuration for Dev/Test was uploaded along with the following prompt:
> ```text
> I'd like to deploy an AKS cluster with a linked Azure Container Registry using the dev/test configuration highlighted in the pasted image. Can you generate all the Terraform files needed for this using the latest azurerm provider and make sure the Terraform is simple, clean and well formatted. Then document the usage of the Terraform in a README.
> ```

# Dev/Test AKS + ACR with Terraform

This Terraform project provisions:

- An Azure Resource Group
- Azure Container Registry (ACR)
- Azure Kubernetes Service (AKS) cluster
- Role assignment linking AKS to ACR (AcrPull), so pods can pull images from your registry

## Prerequisites

- Terraform >= 1.12.2
- Azure CLI (logged in: `az login`)

## Quick start

1. Review or customize variables in `variables.tf` or create a `terraform.tfvars` file (see example below).

2. Initialize and plan:

```bash
terraform init
terraform plan -out tf.plan
```

3. Apply:

```bash
terraform apply tf.plan
```

4. Get kubeconfig and test the cluster:

```bash
# Set kubeconfig context
az aks get-credentials -g $(terraform output -raw resource_group_name) -n $(terraform output -raw aks_cluster_name)

# List nodes
kubectl get nodes -o wide
```

## Variables

Key variables you might adjust:

- `resource_group_name` (default: rg-aks-acr)
- `location` (default: eastus)
- `aks_name` (default: aks-demo)
- `node_vm_size` (default: Standard_DS2_v2)
- `enable_auto_scaling` (default: true)
- `min_count` (default: 2)
- `max_count` (default: 100)
- `node_count` (default: 2) — initial desired size; autoscaler will manage within min/max
- `acr_name_prefix` (default: acr) – will be suffixed to ensure global uniqueness
- `acr_sku` (Basic | Standard | Premium)
- `aks_sku_tier` (Free | Paid)

You can create a `terraform.tfvars` with your overrides, e.g.:

```hcl
resource_group_name = "rg-aks-acr-demo"
location            = "eastus"
aks_name            = "aks-demo-01"
node_vm_size        = "Standard_DS2_v2"
enable_auto_scaling = true
min_count           = 2
max_count           = 100
node_count          = 2
acr_name_prefix     = "acrdemo"
acr_sku             = "Basic"
aks_sku_tier        = "Free"

# optional tags
# tags = {
#   environment = "dev"
#   owner       = "you@example.com"
# }
```

## Dev/Test preset details

This project is preconfigured to match the AKS Dev/Test preset shown in the Azure Portal:

- System pool VM size: `Standard_DS2_v2`
- Autoscaling range: 2–100 nodes (autoscaler enabled)
- Private cluster: disabled
- Availability zones: not set by default
- Azure Policy/Monitor: disabled by default
- Network: Azure CNI with Overlay (`network_plugin = "azure"`, `network_plugin_mode = "overlay"`)
- Network policy: none
- Authentication: Kubernetes RBAC with local accounts enabled

## Notes

- The ACR admin user is disabled for better security. Use `az acr login -n $(terraform output -raw acr_name)` or az acr token/roles if needed.
- AKS uses Azure CNI with Overlay and a Standard load balancer.
- The AKS kubelet managed identity is granted `AcrPull` on the ACR, enabling image pulls from your registry.
- An SSH key is generated for the Linux profile; it is used for node access if ever needed, but you typically won't SSH to nodes in managed clusters.

### Provider versions

Pinned in `providers.tf`:

- `hashicorp/azurerm ~> 4.39.0`
- `hashicorp/random ~> 3.7.2`
- `hashicorp/tls ~> 4.1.0`


### Cleanup

To destroy all resources when done:

```bash
terraform destroy
```
