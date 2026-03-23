data "tfe_github_app_installation" "gha_installation" {
  name = "timelessrelic"
}

resource "tfe_workspace" "timelessrelic_com" {
  name              = "timelessrelic-com"
  organization      = "timelessrelic"
  description       = "Cloudflare DNS and Pages for timelessrelic.com"
  tag_names         = ["production", "cloudflare", "website"]
  working_directory = "timelessrelic.com/terraform"
  auto_apply        = true

  # Only trigger a run when files under terraform/ change.
  trigger_patterns = ["timelessrelic.com/terraform/**"]

  vcs_repo {
    identifier                 = "TimelessRelic/timelessrelic"
    branch                     = "main"
    github_app_installation_id = data.tfe_github_app_installation.gha_installation.id
  }
}

resource "tfe_workspace_settings" "timelessrelic_com" {
  workspace_id   = tfe_workspace.timelessrelic_com.id
  execution_mode = "remote"
}
