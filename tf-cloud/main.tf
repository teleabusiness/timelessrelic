# Look up the GitHub OAuth connection already configured in the TFC organization.
# Prerequisite: connect GitHub in TFC at Settings → Version Control → Providers.
data "tfe_oauth_client" "github" {
  organization     = "timelessrelic"
  service_provider = "github"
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
    identifier     = "TimelessRelic/timelessrelic"
    branch         = "main"
    oauth_token_id = data.tfe_oauth_client.github.oauth_token_id
  }
}

resource "tfe_workspace_settings" "timelessrelic_com" {
  workspace_id   = tfe_workspace.timelessrelic_com.id
  execution_mode = "remote"
}
