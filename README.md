# Spring Boot on Azure App Service with Terraform

This Java 17 starter runs locally or on Linux App Service. The public
`/api/agent` endpoint echoes the question with a placeholder answer.
It has no authentication or LLM integration. Avoid sending sensitive data.

## Run locally

With JDK 17 and Maven installed, run `mvn test` and then
`mvn spring-boot:run`. Open http://localhost:8080/health or
http://localhost:8080/api/agent?question=Hello.

Azure deployment requires an Azure subscription, Terraform 1.6 or newer,
Azure CLI and permission to create the resources below.

## How Terraform creates Azure resources

**You can deploy without creating `terraform.tfvars`.** The PowerShell
steps below supply the required subscription ID through
`TF_VAR_subscription_id`. Terraform uses the project defaults for the
remaining settings.

| File in `infra/` | Purpose |
| --- | --- |
| `main.tf` | Defines the resource group, App Service plan and Linux web app. |
| `variables.tf` | Declares inputs and their defaults. |
| `terraform.tfvars.example` | Shows sample overrides. Terraform ignores this file unless explicitly supplied. |
| `terraform.tfvars` | Optional local overrides loaded automatically and ignored by Git. |
| `versions.tf` | Sets Terraform and Azure provider requirements and configures the subscription. |
| `outputs.tf` | Exposes the app URL, resource names and managed identity principal ID. |

`terraform plan` previews changes. **`terraform apply` creates the resources**
in the selected subscription. You can skip manual resource creation in the
Azure portal. Upload the Spring Boot JAR after Terraform finishes.

## Provision Azure from PowerShell

For a fresh subscription deployment, use a new resource group. If Azure CLI
is missing, run `winget install --exact --id Microsoft.AzureCLI` and reopen
PowerShell. Start in the project root.

```powershell
az login
az account list --output table
az account set --subscription "YOUR-SUBSCRIPTION-ID"
$env:TF_VAR_subscription_id = az account show --query id -o tsv
az account show --query "{name:name,id:id}" -o table
```

Confirm the selected account. Repeat the subscription selection and environment
variable assignment in each new session. Terraform uses your Azure CLI login.

By default Terraform creates rg-springboot-dev in Central India, then a paid
Linux B1 plan named asp-springboot-dev with one worker, then a public Java 17
web app with HTTPS and a managed identity. The default app name is `app-springboot-dev-demo`. If Azure reports that the name is taken, override `app_name` in `infra/terraform.tfvars` and plan again.

### Optional configuration overrides

Skip this step to use the defaults. To customize the region, pricing tier
or app name, run this once from the project root and edit
`infra/terraform.tfvars` before planning.

```powershell
Copy-Item infra/terraform.tfvars.example infra/terraform.tfvars -Confirm
```

### Preview and apply the infrastructure changes

```powershell
terraform -chdir=infra init
terraform -chdir=infra validate
terraform -chdir=infra plan -out=dev.tfplan
```

Review the subscription, region, names and tier. Expect three additions on
a fresh deployment. Applying the saved plan starts billing immediately
without another confirmation. Keep the local state files for future updates.

```powershell
terraform -chdir=infra apply dev.tfplan
```

## Publish the Spring Boot application

Terraform provisions the host. Upload the application separately after
provisioning and whenever the code changes.

```powershell
mvn clean package
if ($LASTEXITCODE -ne 0) { throw "Build failed" }
$group = terraform -chdir=infra output -raw resource_group_name
$app = terraform -chdir=infra output -raw app_name
$url = terraform -chdir=infra output -raw app_url
az webapp deploy --resource-group $group --name $app --src-path target/azure-springboot-1.0.0.jar --type jar
Invoke-RestMethod "$url/health"
```

Expect status healthy after startup. To remove the deployment, review
`terraform -chdir=infra plan -destroy` before running
`terraform -chdir=infra destroy`. Deleting the resource group can remove
everything in it.

For an offline plan test after initialization, use Terraform 1.7 or newer
and run `terraform -chdir=infra test`. The mock provider cannot verify
subscription permissions, quotas or name availability.
