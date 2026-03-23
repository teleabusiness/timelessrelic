variable "cloudflare_api_token" {
  description = "Cloudflare API token. Required permissions: Zone:Edit, DNS:Edit, Cloudflare Pages:Edit. Create at https://dash.cloudflare.com/profile/api-tokens"
  type        = string
  sensitive   = true
}

variable "cloudflare_account_id" {
  description = "Cloudflare account ID, visible in the dashboard URL (dash.cloudflare.com/<account_id>) or the right sidebar on any zone page."
  type        = string
}
