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
web app with HTTPS and a managed identity. The app name includes a stable
suffix derived from the subscription and resource group. To override defaults
or resolve a name conflict, copy infra/terraform.tfvars.example to
infra/terraform.tfvars and edit it before planning.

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
