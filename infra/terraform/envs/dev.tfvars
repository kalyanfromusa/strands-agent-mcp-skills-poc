# =====================================================================================================
# envs/dev.tfvars: the settings of the dev environment (OLD ACCOUNT - 438750401181, SUSPENDED)
#
# DEPRECATED: This account (438750401181) is suspended and unreachable. This file is kept for
# reference only. The active configurations are sky-prod.tfvars and sky-dev.tfvars for account
# 951885766260 "Sky is the Limit".
#
# What this file does
#   Sets the main stack's variables for dev (see ../variables.tf for what each one means).
#
# Where it fits
#   Passed with -var-file=envs/dev.tfvars by the pipeline (ci.yml, deploy.yml, destroy.yml) or by
#   hand. Committed to git because it holds no secrets: secrets come from TF_VAR_* environment
#   variables (GitHub environment secrets). dev is defined but not deployed today (the pipeline blocks it unless DEPLOY_DEV = true).
#
# Step by step
#   1. Terraform loads the defaults in ../variables.tf.
#   2. The values below replace them.
#   3. image_tag is NOT set here: the pipeline passes -var image_tag=<git sha> on every plan/apply.
#   4. Entra ID sign-in is not switched on here (enable_entra stays false, its default).
#
# Key terms
#   tfvars file: a list of name = value settings for Terraform variables.
#   model_id: the Bedrock model (Claude Haiku 4.5 inference profile). Changing it is a one-line edit.
#   seed_data: load the demo orders after deploying. enable_budget: the optional cost alert (off).
# =====================================================================================================
account_id         = "438750401181" # OLD ACCOUNT - SUSPENDED
environment        = "dev"
region             = "us-east-1"
name_prefix        = "shopassist"
model_id           = "us.anthropic.claude-haiku-4-5-20251001-v1:0"
log_retention_days = 7
seed_data          = true
enable_budget      = false
