# Databricks Platform Infrastructure as Code (IaC)

This repository contains Terraform code for managing the Databricks platform infrastructure and related resources in Azure. It is designed to deploy shared infrastructure resources and individual Databricks workspaces using Terraform workspaces and environment-specific `.tfvars` files.

---

## **Folder Structure**

### **`shared-infra/`**
Contains shared infrastructure resources that are used across all Databricks workspaces and other Azure resources. Examples include:
- Shared storage accounts
- Private web authentication workspace
- Shared virtual networks and network security groups

### **`workspace-infra/`**
Contains Terraform code for deploying individual Databricks workspaces. This folder is organized as follows:
- **`environments/`**: Contains environment-specific `.tfvars` files (e.g., `dev.tfvars`, `prd.tfvars`).
- **`scripts/`**: Contains helper scripts for managing Terraform workspaces and backend initialization.
- `main.tf`: Main Terraform configuration for deploying workspaces.
- `variables.tf`: Variable definitions for the workspace deployments.

### **`uc-infra-ops/`**
To manage Databricks Unity Catalog resources, including catalogs, schemas, permissions, and workspace bindings.

---

## **Authentication with Azure**

This repository uses a service principal to authenticate with Azure. The service principal must have **Contributor** access on the subscription.

Before running Terraform, you need to export the following environment variables:

```bash
export ARM_CLIENT_ID=<service-principal-client-id>
export ARM_CLIENT_SECRET=<service-principal-client-secret>
export ARM_SUBSCRIPTION_ID=<azure-subscription-id>
export ARM_TENANT_ID=<azure-tenant-id>
```

Alternatively, you can configure these values directly in Terraform by adding them to the `providers.tf` file:

```hcl
provider "azurerm" {
  features = {}

  client_id       = var.client_id
  client_secret   = var.client_secret
  subscription_id = var.subscription_id
  tenant_id       = var.tenant_id
}
```

And define the variables in `variables.tf` or pass them via `.tfvars` files.

---

## **Private Communication Requirements**

Some resources in this Terraform configuration are **private-only**, such as:
- Databricks workspaces
- Key Vaults
- Storage accounts (Blob storage)

### **Private IP Resolution**
1. **Databricks and Blob Storage**:
   - The private IP addresses of these resources can be resolved from **on-premises servers** because they are connected to Azure via **ExpressRoute**.

2. **Other Resources (e.g., Key Vault)**:
   - For some Azure resources, the private IP address may not be automatically resolved.
   - Communication to these resources should still be possible via **ExpressRoute**.
   - If the private IP cannot be resolved, you may need to manually add a record to the `hosts` file on the server where Terraform is running.

### **How to Verify Connectivity**
1. Use `telnet` or similar tools to confirm connectivity to the private IP address of the resource:
   ```bash
   telnet <private-ip> 443
   ```

2. If connectivity fails due to DNS resolution issues, add an entry to the `hosts` file:
   ```bash
   sudo vi /etc/hosts
   # Add the following line
   <private-ip> <resource-name>.privatelink.azure.com
   ```

   For example:
   ```bash
   10.0.0.5 my-keyvault-name.vaultcore.azure.net
   ```

3. Retry the Terraform command after updating the `hosts` file.

---

## **Usage**

### **1. Deploying Shared Infrastructure**

The shared infrastructure must be deployed first, as it contains resources required by the Databricks workspaces.

1. Navigate to the `shared-infra/` folder:
   ```bash
   cd shared-infra/
   ```

2. Initialize Terraform:
   ```bash
   terraform init
   ```

3. Plan and apply the changes:
   ```bash
   terraform plan
   terraform apply
   ```

---

### **2. Deploying Databricks Workspaces**

1. Navigate to the `workspace-infra/` folder:
   ```bash
   cd workspace-infra/
   ```

2. Initialize Terraform for the desired workspace using the helper script:
   ```bash
   ./scripts/terraform_init.sh <workspace>
   ```

   For example, to initialize the `dev` workspace:
   ```bash
   ./scripts/terraform_init.sh dev
   ```

3. Plan and apply the changes using the corresponding `.tfvars` file:
   ```bash
   terraform plan -var-file=environments/dev.tfvars
   terraform apply -var-file=environments/dev.tfvars
   ```

4. To switch to another workspace (e.g., `prd`), repeat the steps with the appropriate workspace name and `.tfvars` file:
   ```bash
   ./scripts/terraform_init.sh prd
   terraform plan -var-file=environments/prd.tfvars
   terraform apply -var-file=environments/prd.tfvars
   ```

---

## **Common Terraform Commands**

Here are some commonly used Terraform commands:

### **Initialization**
```bash
terraform init
```
Initializes the Terraform working directory and configures the backend.

### **Planning**
```bash
terraform plan -var-file=<environment>.tfvars
```
Generates an execution plan and shows what changes Terraform will make.

### **Applying**
```bash
terraform apply -var-file=<environment>.tfvars
```
Applies the changes required to reach the desired state of the configuration.

### **Destroying**
```bash
terraform destroy -var-file=<environment>.tfvars
```
Destroys all resources managed by the Terraform configuration.

### **Workspace Management**
```bash
terraform workspace list
```
Lists all available workspaces.

```bash
terraform workspace select <workspace>
```
Switches to the specified workspace.

```bash
terraform workspace new <workspace>
```
Creates a new workspace.

---

## **Documentation Links**

For more information, refer to the official Terraform documentation:
- [Terraform CLI Commands](https://developer.hashicorp.com/terraform/cli/commands)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Terraform Workspaces](https://developer.hashicorp.com/terraform/cli/workspaces)

---

## **Best Practices**

1. **Use Terraform Workspaces and `.tfvars` Together**:
   - Terraform workspaces manage the state file for each environment.
   - `.tfvars` files provide environment-specific variable values.

2. **Test in a Sandbox Environment**:
   - Use a separate resource group or naming convention to test changes before applying them to production.

3. **Use Version Control**:
   - Commit changes to Git with meaningful commit messages.
   - Use branches for new features or changes, and merge them into the main branch after testing.

4. **Clean Up Temporary Files**:
   - Add temporary files (e.g., `*.plan`, `*.tfstate`) to `.gitignore` to keep the repository clean.

---

## **Notes**

- Ensure you have the necessary permissions to deploy resources in the Azure subscription.
- The `shared-infra/` folder must be deployed first, as it contains shared resources required by the Databricks workspaces.

## Contributing

Contributions are welcome! Please submit pull requests or open issues for improvements.

## License
