# Developer Tools — Savannaa Terraform Module

Module for the **API & IaC** product surface — the developer-experience layer that sits on top of every other Savannaa service.

Honest scope:

| Product | Surface | Status |
|---|---|---|
| **Env Variables** | `sws_vault_secret` (one per env var, sensitive=true) | ✅ Terraform-native — this module wraps the Vault to give you an IaC-shaped per-var resource. |
| **API Playground** | https://savannaa.com/api-playground | 📋 Console-only by design — it's an interactive tool, not infrastructure. |
| **GitHub Integration** | https://savannaa.com/integrations/github | 📋 Console-only by design — OAuth is per-user/org, not project. |
| **API & IaC dashboard** | https://savannaa.com/api-iac | 📋 Console-only — meta-page that *generates* terraform/pulumi/cdk for resources you've created in the console (see [Reverse import](#reverse-import) below). |

The README walks the steps end-to-end + shows how to consume the env vars from your `sws_serverless_container` / `sws_instance` workloads.

---

## Prerequisites

1. A Savannaa account → **API key** from https://savannaa.com/account/api-keys.
2. **terraform** ≥ 1.5 ([install](https://developer.hashicorp.com/terraform/install)).

That's it — no network or other infrastructure required for this module.

---

## Step-by-step

### 1. Clone

```bash
git clone https://github.com/savannaacloud/developer-tools.git
cd developer-tools
```

### 2. Set credentials

```bash
export SWS_API_URL="https://savannaa.com"
export SWS_API_KEY="sws_..."           # https://savannaa.com/account/api-keys
```

### 3. Configure variables

```bash
cp terraform.tfvars.example terraform.tfvars
$EDITOR terraform.tfvars               # add/remove env vars; set `null` for backend-generated values
```

`var.env_vars` is the main knob — a `map(string)` where:
* the key is the env-var name (`DATABASE_URL`, `JWT_SECRET`, …)
* the value is the secret payload
* setting the value to `null` makes the backend auto-generate a deterministic 43-char token

The whole variable is `sensitive = true` so terraform never prints it.

### 4. Initialise

```bash
terraform init
```

### 5. Preview

```bash
terraform plan
```

You should see one `sws_vault_secret` per entry in `var.env_vars` — defaults are 5 secrets (`DATABASE_URL`, `REDIS_URL`, `JWT_SECRET`, `LOG_LEVEL`, `APP_ENV`).

### 6. Apply

```bash
terraform apply
```

~5 seconds. Vault is a fast-path resource — no VM boot.

### 7. Open the API Playground

```bash
terraform output -raw playground_url
# → https://savannaa.com/api-playground
```

Open it in your browser. It uses your existing session auth (the same `SWS_API_KEY`); every endpoint your key can hit shows up in the sidebar with a "Try it" button and auto-generated `curl`, `python`, `go`, and `sws-cli` snippets.

### 8. Authorise GitHub Integration (one-time per Savannaa org)

```bash
terraform output -raw github_integration_url
# → https://savannaa.com/integrations/github
```

OAuth your GitHub account once. After this:
* `sws_pipeline` resources auto-register their build webhook in the target GitHub repo.
* The console's "Connect" buttons on repos work without you ever copying webhook URLs.

### 9. Read an env var value

```bash
terraform output -raw env_var_values | jq -r '.JWT_SECRET'
# → backend-generated 43-char token
```

### 10. Tear down

```bash
terraform destroy
```

~3 seconds.

---

## Layout

```
developer-tools/
├── README.md                    ← you are here
├── versions.tf                  ← provider pin (sws ~> 0.4)
├── variables.tf                 ← env_vars map (sensitive), descriptions
├── main.tf                      ← sws_vault_secret loop + console-only refs
├── outputs.tf                   ← env var ids, names, values (sensitive), console URLs
├── terraform.tfvars.example     ← copy → terraform.tfvars and edit
├── .gitignore                   ← keeps state + secret material out of git
└── examples/
    └── minimal/                 ← single env var; smoke-test
```

---

## How to use these in your apps

This module just **creates** the env vars. To **inject** them into a workload, reference the secret id from the compute resource:

### Serverless containers

```hcl
module "envs" {
  source = "github.com/savannaacloud/developer-tools"
}

resource "sws_serverless_container" "app" {
  name       = "myapp"
  image      = "registry.savannaa.com/myorg/myapp:latest"
  network_id = var.network_id

  config = jsonencode({
    env_secrets = [
      module.envs.env_var_ids["DATABASE_URL"],
      module.envs.env_var_ids["REDIS_URL"],
      module.envs.env_var_ids["JWT_SECRET"],
    ]
  })
}
```

The platform mounts each secret as an env var named after the secret's friendly name (the part after `${prefix}-env-`).

### VMs

VMs don't get auto-env-injection from terraform. Two options:
1. Mount via `cloud-init`: pass the secret value as `user_data`.
2. Pull at boot via the `sws` CLI: `sws secrets get DATABASE_URL`.

Both flows are documented at https://savannaa.com/docs/secrets-injection.

---

## Reverse import

If you've been creating resources by hand in the console for a while and want to back-fill terraform, the **API & IaC dashboard** can generate the HCL for you:

1. Open https://savannaa.com/api-iac.
2. Pick the resources you want to import (multi-select).
3. Click "Export → terraform".
4. Save the result to a `.tf` file in your repo.
5. Run `terraform import` for each — the dashboard shows the exact command with the resource id pre-filled.

The exporter also produces pulumi / cdk snippets if you're not on terraform.

---

## Common gotchas

* **Env var value shows as `(sensitive value)` in plan** — that's by design. Use `terraform output -raw env_var_<NAME>_value` to read it back.
* **Pushing a value of `""` (empty string)** — Savannaa rejects empty strings to prevent silent misconfig. Use a real value or leave unset (= `null` for backend-generated).
* **`KeyError: 'secrets'`** — your python-backend predates PRs #313 / #316. Pull the latest image.
* **GitHub Integration page redirects back to console** — your GitHub session expired. Sign in to GitHub first, then re-click the integration link.

---

## Region toggle

```hcl
region = "ng-lagos-1"     # was "ng-abuja-1"
```

Secrets are region-scoped. Apply per region you have workloads in.

---

## Support

* Console: https://savannaa.com/api-iac
* Docs: https://savannaa.com/docs
* Issues with this module: https://github.com/savannaacloud/developer-tools/issues
