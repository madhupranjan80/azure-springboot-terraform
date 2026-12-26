mock_provider "azurerm" {}

variables {
  subscription_id = "00000000-0000-4000-8000-000000000001"
}

run "development" {
  command = plan
  assert {
    condition = (azurerm_service_plan.plan.sku_name == "B1" &&
      azurerm_service_plan.plan.worker_count == 1 &&
      startswith(output.app_name, "app-springboot-") &&
    azurerm_linux_web_app.app.site_config[0].health_check_path == "/health")
    error_message = "Check the development plan, app name and health endpoint."
  }
}
