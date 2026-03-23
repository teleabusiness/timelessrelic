# ─── Zone ────────────────────────────────────────────────────────────────────

resource "cloudflare_zone" "timelessrelic" {
  account_id = var.cloudflare_account_id
  zone       = "timelessrelic.com"
  plan       = "free"
}

# ─── Cloudflare Pages ────────────────────────────────────────────────────────

resource "cloudflare_pages_project" "site" {
  account_id        = var.cloudflare_account_id
  name              = "timelessrelic-com"
  production_branch = "main"

  source {
    type = "github"
    config {
      owner                         = "TimelessRelic"
      repo_name                     = "timelessrelic"
      production_branch             = "main"
      pr_comments_enabled           = true
      deployments_enabled           = true
      production_deployment_enabled = true
    }
  }

  build_config {
    build_command   = "npm run build"
    destination_dir = "dist"
    root_dir        = "timelessrelic.com"
  }
}

# Attach the apex domain to Pages.
resource "cloudflare_pages_domain" "apex" {
  account_id   = var.cloudflare_account_id
  project_name = cloudflare_pages_project.site.name
  domain       = "timelessrelic.com"

  depends_on = [cloudflare_record.apex]
}

# Attach www so Cloudflare can serve/redirect it.
resource "cloudflare_pages_domain" "www" {
  account_id   = var.cloudflare_account_id
  project_name = cloudflare_pages_project.site.name
  domain       = "www.timelessrelic.com"

  depends_on = [cloudflare_record.www]
}

# ─── DNS — Website ───────────────────────────────────────────────────────────

# Apex → Pages (Cloudflare proxied, CNAME flattening at root).
resource "cloudflare_record" "apex" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "@"
  type    = "CNAME"
  content   = "${cloudflare_pages_project.site.name}.pages.dev"
  proxied = true
}

# www → apex (proxied; redirect rule below does the 301).
resource "cloudflare_record" "www" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "www"
  type    = "CNAME"
  content   = "timelessrelic.com"
  proxied = true
}

# Redirect www → apex permanently.
resource "cloudflare_ruleset" "redirect_www" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "www to apex redirect"
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules {
    action      = "redirect"
    description = "301 www.timelessrelic.com → timelessrelic.com"
    enabled     = true
    expression  = "(http.host eq \"www.timelessrelic.com\")"

    action_parameters {
      from_value {
        status_code = 301
        target_url {
          expression = "concat(\"https://timelessrelic.com\", http.request.uri.path)"
        }
        preserve_query_string = true
      }
    }
  }
}

# ─── DNS — Migadu MX ─────────────────────────────────────────────────────────

resource "cloudflare_record" "mx_primary" {
  zone_id  = cloudflare_zone.timelessrelic.id
  name     = "@"
  type     = "MX"
  content    = "aspmx1.migadu.com"
  priority = 10
}

resource "cloudflare_record" "mx_secondary" {
  zone_id  = cloudflare_zone.timelessrelic.id
  name     = "@"
  type     = "MX"
  content    = "aspmx2.migadu.com"
  priority = 20
}

# Wildcard MX for subdomain addressing (e.g. anything@user.timelessrelic.com).
resource "cloudflare_record" "mx_wildcard_primary" {
  zone_id  = cloudflare_zone.timelessrelic.id
  name     = "*"
  type     = "MX"
  content    = "aspmx1.migadu.com"
  priority = 10
}

resource "cloudflare_record" "mx_wildcard_secondary" {
  zone_id  = cloudflare_zone.timelessrelic.id
  name     = "*"
  type     = "MX"
  content    = "aspmx2.migadu.com"
  priority = 20
}

# ─── DNS — Migadu TXT ────────────────────────────────────────────────────────

resource "cloudflare_record" "migadu_verify" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "@"
  type    = "TXT"
  content   = "hosted-email-verify=1r4cba9q"
}

resource "cloudflare_record" "spf" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "@"
  type    = "TXT"
  content   = "v=spf1 include:spf.migadu.com -all"
}

resource "cloudflare_record" "dmarc" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "_dmarc"
  type    = "TXT"
  content   = "v=DMARC1; p=quarantine;"
}

# ─── DNS — Migadu DKIM ───────────────────────────────────────────────────────

resource "cloudflare_record" "dkim_key1" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "key1._domainkey"
  type    = "CNAME"
  content   = "key1.timelessrelic.com._domainkey.migadu.com"
}

resource "cloudflare_record" "dkim_key2" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "key2._domainkey"
  type    = "CNAME"
  content   = "key2.timelessrelic.com._domainkey.migadu.com"
}

resource "cloudflare_record" "dkim_key3" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "key3._domainkey"
  type    = "CNAME"
  content   = "key3.timelessrelic.com._domainkey.migadu.com"
}

# ─── DNS — Migadu Autoconfig ─────────────────────────────────────────────────

# Thunderbird autoconfig.
resource "cloudflare_record" "autoconfig" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "autoconfig"
  type    = "CNAME"
  content   = "autoconfig.migadu.com"
}

# Outlook autodiscovery.
resource "cloudflare_record" "autodiscover" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "_autodiscover._tcp"
  type    = "SRV"
  data {
    service  = "_autodiscover"
    proto    = "_tcp"
    name     = "timelessrelic.com"
    priority = 0
    weight   = 1
    port     = 443
    target   = "autodiscover.migadu.com"
  }
}

# Generic service discovery records.
resource "cloudflare_record" "smtp_submissions" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "_submissions._tcp"
  type    = "SRV"
  data {
    service  = "_submissions"
    proto    = "_tcp"
    name     = "timelessrelic.com"
    priority = 0
    weight   = 1
    port     = 465
    target   = "smtp.migadu.com"
  }
}

resource "cloudflare_record" "imap" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "_imaps._tcp"
  type    = "SRV"
  data {
    service  = "_imaps"
    proto    = "_tcp"
    name     = "timelessrelic.com"
    priority = 0
    weight   = 1
    port     = 993
    target   = "imap.migadu.com"
  }
}

resource "cloudflare_record" "pop3" {
  zone_id = cloudflare_zone.timelessrelic.id
  name    = "_pop3s._tcp"
  type    = "SRV"
  data {
    service  = "_pop3s"
    proto    = "_tcp"
    name     = "timelessrelic.com"
    priority = 0
    weight   = 1
    port     = 995
    target   = "pop.migadu.com"
  }
}
