resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = { environment = var.environment, managed_by = "terraform" }
}

resource "azurerm_service_plan" "plan" {
  name                = var.plan_name
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  os_type             = "Linux"
  sku_name            = var.sku_name
  worker_count        = var.worker_count
  tags                = azurerm_resource_group.rg.tags
}

resource "azurerm_linux_web_app" "app" {
  name                = coalesce(var.app_name, "app-springboot-${substr(sha256("${var.subscription_id}/${var.resource_group_name}"), 0, 12)}")
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  service_plan_id     = azurerm_service_plan.plan.id
  https_only          = true
  identity { type = "SystemAssigned" }
  site_config {
    ftps_state                        = "Disabled"
    minimum_tls_version               = "1.2"
    always_on                         = true
    health_check_eviction_time_in_min = 5
    health_check_path                 = "/health"
    app_command_line                  = "java -jar /home/site/wwwroot/app.jar"
    application_stack {
      java_server         = "JAVA"
      java_server_version = var.java_version
      java_version        = var.java_version
    }
  }
  app_settings = {
    ENVIRONMENT = var.environment
  }
  tags = azurerm_resource_group.rg.tags
}
