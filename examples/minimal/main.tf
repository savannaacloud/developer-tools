terraform {
  required_providers {
    sws = { source = "savannaacloud/sws", version = "~> 0.4" }
  }
}

# Smallest Developer Tools footprint: one env var. Apply this to verify
# Vault routing + sensitive-attr handling work before turning on the
# fuller module.

resource "sws_vault_secret" "log_level" {
  name = "devtools-minimal-LOG_LEVEL"
  config = jsonencode({
    description   = "smoke-test env var"
    value         = "debug"
    rotation_days = 0
  })
}

output "env_var_id" { value = sws_vault_secret.log_level.id }
