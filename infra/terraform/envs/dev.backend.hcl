# =====================================================================================================
# envs/sky-dev.backend.hcl: where Terraform keeps the state of the dev main stack in Sky account
#
# What this file does
#   Names the S3 state bucket (created by ../bootstrap) and the state file main/sky-dev.tfstate in
#   account 951885766260 "Sky is the Limit".
#
# Where it fits
#   Read by `terraform init -backend-config=envs/sky-dev.backend.hcl` (the pipeline runs this in every
#   job; locally add -reconfigure to switch a folder between environments). dev is the initial target
#   for migration; prod will follow once dev is verified. No secrets in here.
#
# Step by step
#   1. bucket/key/region: the state file s3://<bucket>/main/sky-dev.tfstate in us-east-1.
#   2. encrypt: the state file is stored encrypted.
#   3. use_lockfile: Terraform writes main/sky-dev.tfstate.tflock while it works, so two runs can't
#      change the dev stack at the same time.
#
# Key terms
#   State: Terraform's record of what it created (ids, ARNs, generated demo passwords). Sensitive.
#   Backend: where the state is stored.
#   Sky account: AWS account ID 951885766260, region us-east-1, SSO profile "sky".
# =====================================================================================================
bucket       = "shopassist-tfstate-951885766260-us-east-1"
key          = "main/sky-dev.tfstate"
region       = "us-east-1"
encrypt      = true
use_lockfile = true
