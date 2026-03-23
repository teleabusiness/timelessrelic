terraform {
  required_providers {
    tfe = {
      source  = "hashicorp/tfe"
      version = "~> 0.57"
    }
  }

  required_version = ">= 1.9"
}

provider "tfe" {
  # Authenticates via TFE_TOKEN env var or ~/.terraform.d/credentials.tfrc.json.
  # Run this with a user API token (not org/team) — required for GitHub App lookups.
}
