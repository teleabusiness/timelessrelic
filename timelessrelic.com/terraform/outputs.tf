output "nameservers" {
  description = "Cloudflare nameservers — update these at your registrar to activate the zone."
  value       = cloudflare_zone.timelessrelic.name_servers
}

output "pages_default_url" {
  description = "Default Cloudflare Pages URL (always available, even before DNS is set up)."
  value       = "https://${cloudflare_pages_project.site.subdomain}.pages.dev"
}
