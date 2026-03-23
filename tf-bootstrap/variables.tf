variable "tfe_token" {
  description = "TFC user API token to inject as TFE_TOKEN into the tf-cloud workspace."
  type        = string
  sensitive   = true
}
