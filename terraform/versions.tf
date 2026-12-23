terraform {
  required_version = ">= 1.5.0"

  required_providers {
    grafana = {
      source  = "grafana/grafana"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    key     = "grafana/terraform.tfstate"
    profile = "terraform-state"
  }
}
