variable "github_app_installation_id" {
  description = "GitHub App installation ID. Set this as a workspace variable in the tf-cloud workspace in TFC. Find it via the TFC API: curl -H 'Authorization: Bearer $TFE_TOKEN' https://app.terraform.io/api/v2/github-app/installations"
  type        = string
}
