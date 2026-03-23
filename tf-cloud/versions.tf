terraform {
  cloud {
    organization = "timelessrelic"
    workspaces {
      name = "tf-cloud"
    }
  }

  required_providers {
    tfe = {
      source  = "hashicorp/tfe"
      version = "~> 0.57"
    }
  }

  required_version = ">= 1.9"
}
