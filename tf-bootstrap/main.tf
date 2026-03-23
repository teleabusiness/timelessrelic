resource "tfe_workspace" "tf_cloud" {
  name              = "tf-cloud"
  organization      = "timelessrelic"
  description       = "Manages all TFC workspaces for the timelessrelic organization"
  tag_names         = ["management"]
  working_directory = "tf-cloud"
  auto_apply        = true
}

resource "tfe_workspace_settings" "tf_cloud" {
  workspace_id   = tfe_workspace.tf_cloud.id
  execution_mode = "remote"
}

# Seed the user API token so tf-cloud's tfe provider can authenticate back to TFC.
resource "tfe_variable" "tfe_token" {
  key          = "TFE_TOKEN"
  value        = var.tfe_token
  category     = "env"
  sensitive    = true
  workspace_id = tfe_workspace.tf_cloud.id
  description  = "User API token for the TFE provider running inside the tf-cloud workspace"
}
