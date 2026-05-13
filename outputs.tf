output "env_var_ids" {
  description = "Map of env-var-name → secret id. Use these in your compute resources' env_secrets attribute."
  value       = { for k, v in sws_vault_secret.env : k => v.id }
}

output "env_var_names" {
  description = "Map of env-var-name → fully-qualified secret name (Savannaa's ARN-equivalent)."
  value       = { for k, v in sws_vault_secret.env : k => v.name }
}

output "env_var_values" {
  description = "Map of env-var-name → value (sensitive). Use `terraform output -json env_var_values | jq` to inspect."
  value       = { for k, v in sws_vault_secret.env : k => try(v.value, null) }
  sensitive   = true
}

output "playground_url" {
  description = "Open the API Playground filtered to this project's resources."
  value       = "https://savannaa.com/api-playground"
}

output "github_integration_url" {
  description = "Authorise your GitHub org once per Savannaa account."
  value       = "https://savannaa.com/integrations/github"
}
