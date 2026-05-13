variable "prefix" {
  description = "Prefix for every resource name so multiple environments coexist."
  type        = string
  default     = "devtools"
}

variable "region" {
  description = "Savannaa region: ng-abuja-1 or ng-lagos-1."
  type        = string
  default     = "ng-abuja-1"
}

variable "env_vars" {
  description = <<-EOT
    Map of env-var-name → value. Stored as sensitive secrets so terraform
    state, plan output, and apply output never show the plaintext. Inject
    into compute resources via the platform's env-injection pattern (see
    README "How to use these in your apps"). Common conventions:

      DATABASE_URL, REDIS_URL, STRIPE_API_KEY, OPENAI_API_KEY, JWT_SECRET, ...

    Setting a value to `null` lets the backend auto-generate a
    deterministic 43-char token (PR #317), useful for secrets you don't
    care about but need to exist.
  EOT
  type      = map(string)
  sensitive = true
  default = {
    DATABASE_URL  = "postgres://user:pass@db.internal:5432/app"
    JWT_SECRET    = null               # backend-generated
    LOG_LEVEL     = "info"
    APP_ENV       = "production"
  }
}

variable "env_var_descriptions" {
  description = "Optional friendly descriptions per env-var (purely for the console UI)."
  type        = map(string)
  default = {
    DATABASE_URL = "Primary application database connection string"
    JWT_SECRET   = "Signing key for app-issued JWTs — rotate via SECRET_SEED on backend"
    LOG_LEVEL    = "Verbosity for the workload logger"
    APP_ENV      = "Environment marker — production | staging | dev"
  }
}
