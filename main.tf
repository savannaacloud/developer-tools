locals {
  prefix = var.prefix
}

# ── Env Variables ──────────────────────────────────────────────────────────
# Project-scoped environment variables.
#
# Savannaa doesn't have a separate `sws_env_var` resource — env vars live
# in the Secrets Vault and get injected into compute resources at boot.
# This module wraps `sws_vault_secret` once per env var so the IaC-shaped
# UX matches user expectations (one terraform resource per env var).
#
# Each secret is sensitive=true on the schema; terraform never prints
# the value in plan/apply. Retrieve a single value with
#   terraform output -raw env_var_DATABASE_URL_value
# or programmatically:
#   terraform output -json env_var_values | jq -r '.DATABASE_URL'

resource "sws_vault_secret" "env" {
  # Keys are env-var names (DATABASE_URL etc) — not sensitive even though
  # the VALUES are. Use nonsensitive(toset(keys(...))) so terraform lets
  # us iterate while preserving sensitivity of each value at lookup.
  for_each = nonsensitive(toset(keys(var.env_vars)))

  name = "${local.prefix}-env-${each.key}"
  config = jsonencode({
    description   = lookup(var.env_var_descriptions, each.key, "Application env var ${each.key}")
    value         = var.env_vars[each.key]  # null → backend auto-generates deterministically
    rotation_days = 0
    tags          = {
      kind  = "env-var"
      group = local.prefix
    }
  })
}

# ── API Playground, GitHub Integration ─────────────────────────────────────
# These are console-only developer-experience features. There is no
# terraform resource for them and there won't be — they're not
# infrastructure, they're tools for working with the infrastructure:
#
#   API Playground       https://savannaa.com/api-playground
#                        Interactive REST explorer with auto-generated
#                        curl / python / go / sdk snippets for every
#                        endpoint your API key can hit. Auth uses your
#                        existing SWS_API_KEY so terraform users see
#                        the same data as the playground.
#
#   GitHub Integration   https://savannaa.com/integrations/github
#                        OAuth your savannaa account to GitHub once, then
#                        any sws_pipeline you create (see the
#                        application-integration module) auto-registers
#                        its webhook in the repo without you copying
#                        URLs around. This is a per-user, per-org thing
#                        — not a terraformable resource.
#
#   API & IaC dashboard  https://savannaa.com/api-iac
#                        Landing page for everything in this module
#                        plus generated terraform/pulumi/cdk snippets
#                        for resources you've created in the console.
#                        "Reverse-engineering" your manual setup into
#                        terraform — see README "Reverse import".
