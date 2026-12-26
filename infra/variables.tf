variable "subscription_id" {
  type = string
}

variable "resource_group_name" {
  type    = string
  default = "rg-springboot-dev"
}

variable "location" {
  type    = string
  default = "centralindia"
}

variable "app_name" {
  type    = string
  default = "app-springboot-dev-demo"
}

variable "plan_name" {
  type    = string
  default = "asp-springboot-dev"
}

variable "sku_name" {
  type    = string
  default = "B1"
}

variable "worker_count" {
  type    = number
  default = 1
}

variable "java_version" {
  type    = string
  default = "17"
}

variable "environment" {
  type    = string
  default = "dev"
}
