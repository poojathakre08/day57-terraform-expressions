terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

variable "environments" {
  type = map(string)
  default = {
    /*default = {
    dev  = "Development environment"
    test = "Testing environment"
    prod = "Production environment"
  }*/
    
    dev  = "Development environment"
    staging = "Staging environment"
    prod = "Production environment - Mission Critical"
  }
}

variable "instance_sizes" {
  type = map(string)
  default = {
    dev  = "small"
    prod = "large"
  }
}

variable "target_env" {
  type    = string
  default = "prod"
}

locals {
  # 1. Count environments with length()
  env_count = length(var.environments)

  # 2. Transform text with upper() and lower()
  upper_target = upper(var.target_env)
  lower_sample = lower("DEVOPS WINTER ARC")

  # 3. Combine environment names with join()
  env_list_joined = join(", ", keys(var.environments))

  # 4. Conditional expression: production vs non-production
  env_classification = var.target_env == "prod" ? "Production Tier (High Availability)" : "Non-Production Tier (Standard)"

  # 5. For expression returning uppercase environment names
  uppercase_envs = [for env_key, env_desc in var.environments : upper(env_key)]

  # 6. lookup() with a fallback default ("medium" when "test" is missing)
  test_instance_size = lookup(var.instance_sizes, "test", "medium")
}

resource "local_file" "environment" {
  for_each = var.environments

  filename = "${path.module}/${each.key}.txt"
  content  = <<-EOT
    ${upper(each.key)}: ${each.value}
    Tier: ${each.key == "prod" ? "Production" : "Non-Production"}
    Instance Size: ${lookup(var.instance_sizes, each.key, "medium")}
  EOT
}

output "exercise_results" {
  value = {
    environment_count   = local.env_count
    upper_target        = local.upper_target
    lower_sample        = local.lower_sample
    joined_environments = local.env_list_joined
    target_tier         = local.env_classification
    uppercase_env_list  = local.uppercase_envs
    looked_up_test_size = local.test_instance_size
  }
}