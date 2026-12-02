# AWS Account Migration Runbook: 438750401181 → 951885766260 (Sky)

## Overview

This runbook guides the migration of ShopAssist from the suspended AWS account **438750401181** to the new account **951885766260** ("Sky is the Limit"). The migration involves bootstrapping the new account, deploying all infrastructure with Terraform, and updating GitHub Actions workflows.

**IMPORTANT:** The old account is suspended and unreachable. All resources, state, images, and secrets are gone. This is a fresh deployment, not a migration with data preservation.

---

## Target Account Details

| Property | Value |
|---|---|
| Account Name | Sky is the Limit |
| Account ID | `951885766260` |
| Region | `us-east-1` |
| Local AWS CLI Profile | `sky` |
| SSO Login | `aws sso login --profile sky` |
| Organization | Yes (using IAM Identity Center) |
| Access Method | SSO only (no IAM users, no long-lived keys) |

**Local AWS CLI configuration** (`~/.aws/config`):
```ini
[sso-session sky]
sso_start_url = https://ssoins-72239397a7c089b9.portal.us-east-1.app.aws
sso_region = us-east-1
sso_registration_scopes = sso:account:access

[profile sky]
sso_session = sky
sso_account_id = 951885766260
sso_role_name = AdministratorAccess
region = us-east-1
```

---

## Prerequisites

### Local Machine
- [x] AWS CLI v2 configured with SSO profile `sky`
- [x] Terraform >= 1.10
- [x] Git
- [x] Python 3.12 + `uv` (for seeding data)
- [x] Access to GitHub repository `kalyanfromusa/strands-agent-mcp-skills-poc`

### AWS Account (Sky - 951885766260)
- [x] Administrator-level access via SSO
- [x] Bedrock model access: `us.anthropic.claude-haiku-4-5-20251001-v1:0` in `us-east-1`
  - **ACTION REQUIRED:** Accept the model's terms in the Bedrock console
- [x] Service quotas sufficient for:
  - AgentCore Runtime (2 runtimes)
  - Lambda (5 functions, reserved concurrency for chat relay)
  - DynamoDB (3 on-demand tables)
  - ECR (5 repositories)
  - Cognito (1 user pool)

### GitHub
- [x] Repository: `kalyanfromusa/strands-agent-mcp-skills-poc` (public)
- [x] Environments: `dev` and `prod` (will be updated with new role ARNs)
- [x] Repository variables: `AWS_REGION`, `AWS_PLAN_ROLE`, `DEPLOY_DEV`
- [x] Environment variables: `AWS_APPLY_ROLE` (per environment)
- [x] Write access to update variables and secrets

---

## Phase 1: Bootstrap (State Bucket + Local Verification)

### Step 1.1: Authenticate to Sky Account

```bash
# From the repository root
cd e:\strands-skills-mcp-poc

# Log in via SSO
aws sso login --profile sky

# Verify identity
aws sts get-caller-identity --profile sky
```

**Expected output:**
```json
{
  "UserId": "...",
  "Account": "951885766260",
  "Arn": "arn:aws:sts::951885766260:assumed-role/AWSReservedSSO_AdministratorAccess_..."
}
```

**STOP if the Account is not `951885766260`.**

### Step 1.2: Initialize Bootstrap Stack

```powershell
# Set the profile for all subsequent commands
$env:AWS_PROFILE = "sky"

# Navigate to bootstrap directory
cd infra\terraform\bootstrap

# Initialize Terraform (downloads providers, local state)
terraform init
```

**Expected:** Provider downloads, local backend initialized.

### Step 1.3: Plan Bootstrap

```powershell
# Plan: show what will be created
terraform plan -out=tfplan
```

**Review the plan carefully:**
- **1 S3 bucket:** `shopassist-tfstate-951885766260-us-east-1`
- Encryption enabled, versioning suspended, public access blocked
- Lifecycle rules for cleanup

**Expected resource count:** `Plan: 6 to add, 0 to change, 0 to destroy`

### Step 1.4: Apply Bootstrap

```powershell
# Apply the plan
terraform apply tfplan
```

**Verification:**
```powershell
# Check the bucket exists
aws s3 ls s3://shopassist-tfstate-951885766260-us-east-1 --profile sky
```

**Expected:** Empty bucket (no error).

**Save the outputs:**
```powershell
terraform output
```

**Record:** `state_bucket_name` for reference.

---

## Phase 2: Platform (ECR, OIDC, CI Roles)

### Step 2.1: Navigate and Initialize

```powershell
cd ..\platform

# Check if GitHub OIDC provider already exists
aws iam list-open-id-connect-providers --profile sky --query 'OpenIDConnectProviderList[?contains(Arn, `token.actions.githubusercontent.com`)].Arn' --output text
```

**If a provider ARN is returned:**
- Set `create_oidc_provider = false` in a `terraform.tfvars` file or use `-var`

**If empty:**
- Use the default (`create_oidc_provider = true`)

### Step 2.2: Initialize Platform with New Backend

```powershell
# Initialize with the Sky backend configuration
terraform init -backend-config=backend-sky.hcl
```

**Expected:** S3 backend initialized, `platform.tfstate` key created.

### Step 2.3: Plan Platform

```powershell
# Plan (adjust create_oidc_provider if needed)
terraform plan -var="create_oidc_provider=true" -out=tfplan
```

**Review the plan:**
- **5 ECR repositories:** `shopassist-{agent,support-mcp,orders-lambda,role-mapper,chat-relay}`
  - Lifecycle: keep 2 images per repo
  - Scan on push enabled
  - Immutable tags
- **1 OIDC provider** (if creating): `token.actions.githubusercontent.com`
- **3 IAM roles:**
  - `shopassist-gha-plan` (trust: main + PRs)
  - `shopassist-gha-apply-dev` (trust: `environment:dev`)
  - `shopassist-gha-apply-prod` (trust: `environment:prod`)
- **2 IAM permissions boundaries:** `shopassist-{dev,prod}-boundary`

**Expected resource count:** Approximately 20-25 resources.

### Step 2.4: Apply Platform

```powershell
terraform apply tfplan
```

**Verification:**
```powershell
# List ECR repositories
aws ecr describe-repositories --profile sky --query 'repositories[?starts_with(repositoryName, `shopassist`)].repositoryName' --output table

# List IAM roles
aws iam list-roles --profile sky --query 'Roles[?starts_with(RoleName, `shopassist-gha`)].RoleName' --output table
```

**Expected:**
- 5 ECR repos
- 3 CI roles

### Step 2.5: Record Role ARNs

```powershell
terraform output
```

**Save these values** for GitHub configuration:
- `plan_role_arn`
- `apply_role_dev_arn`
- `apply_role_prod_arn`

---

## Phase 3: GitHub Configuration

### Step 3.1: Update Repository Variables

Navigate to: `https://github.com/kalyanfromusa/strands-agent-mcp-skills-poc/settings/variables/actions`

**Update:**
1. `AWS_REGION` → `us-east-1` (should already be set)
2. `AWS_PLAN_ROLE` → `<plan_role_arn from Step 2.5>`
3. `DEPLOY_DEV` → `true` (to enable dev deployments)

### Step 3.2: Update Environment Variables

**For environment `dev`:**
Navigate to: `https://github.com/kalyanfromusa/strands-agent-mcp-skills-poc/settings/environments/dev`

- `AWS_APPLY_ROLE` → `<apply_role_dev_arn from Step 2.5>`

**For environment `prod`:**
Navigate to: `https://github.com/kalyanfromusa/strands-agent-mcp-skills-poc/settings/environments/prod`

- `AWS_APPLY_ROLE` → `<apply_role_prod_arn from Step 2.5>`

### Step 3.3: Verify GitHub Environment Protection

**For `prod` environment:**
- Required reviewers: **At least 1 reviewer must be configured**
- Deployment branches: **Only `main` branch allowed**

---

## Phase 4: First Deployment (Main Stack - Dev Environment)

### Step 4.1: Commit Migration Changes

```powershell
# Return to repo root
cd ..\..\..

# Check git status
git status

# Stage migration files
git add infra/terraform/envs/sky-*.tfvars
git add infra/terraform/envs/sky-*.backend.hcl
git add infra/terraform/providers.tf
git add infra/terraform/variables.tf
git add infra/terraform/platform/backend-sky.hcl
git add docs/MIGRATION-RUNBOOK.md

# Commit
git commit -m "Add Sky account configuration and migration runbook

- Add sky-dev and sky-prod tfvars/backend configs for account 951885766260
- Add account_id variable and allowed_account_ids safety guard to provider
- Create platform backend-sky.hcl for new account
- Mark old account configs (438750401181) as deprecated
- Add comprehensive migration runbook"

# Push to migration branch
git push origin migrate-to-sky-account
```

### Step 4.2: Open Pull Request

1. Open PR: `migrate-to-sky-account` → `main`
2. Title: `Migrate to Sky account (951885766260)`
3. Description: Link to this runbook
4. **Wait for CI checks** (plan will fail because images don't exist yet; that's expected)

### Step 4.3: Merge to Main

After review, merge the PR. The `build.yml` workflow will run on main but won't push images (by design).

### Step 4.4: Manual Bootstrap of First Image

The deploy workflow requires images in ECR, but images are built only in GitHub Actions. To bootstrap:

**Option A: Run deploy workflow (will build + push + deploy)**
1. Go to Actions → `deploy` → Run workflow
2. Inputs:
   - `target_env`: `dev`
   - `image_tag`: *empty* (uses current main commit SHA)
3. The workflow will:
   - Build all 5 images (native arm64)
   - Scan them
   - Push to ECR
   - Deploy the main stack

**Option B: Trigger a build first (safer)**
Merge any trivial change to `main` to trigger `build.yml`, then deploy.

### Step 4.5: Monitor First Deploy

Watch the GitHub Actions workflow:
- **prepare job:** validates inputs, runs unit tests
- **plan job:** reads main stack plan summary (no approval for dev)
- **deploy job:** builds images, pushes to ECR, applies Terraform, runs smoke test

**Expected duration:** 20-30 minutes (image builds are slow on first run).

### Step 4.6: Verify Deployment

```powershell
# Check outputs file was created
Get-Content .deploy\dev\outputs.json | ConvertFrom-Json | Format-List

# Verify agent runtime
aws --profile sky bedrock-agentcore list-agent-runtimes --query 'runtimeList[?name==`shopassist_dev_agent`]'

# Verify DynamoDB tables
aws --profile sky dynamodb list-tables --query 'TableNames[?starts_with(@, `shopassist-dev-`)]'
```

**Expected:**
- Outputs JSON with all resource IDs/ARNs/URLs
- Agent runtime `shopassist_dev_agent` exists
- 3 DynamoDB tables: `shopassist-dev-{orders,returns,tickets}`

### Step 4.7: Test the Agent Locally

```powershell
# From repo root
uv run python scripts\invoke_agent.py --env dev --user alice --prompt "Where is order 1042?"
```

**Expected:**
- Agent responds with order details
- No errors

---

## Phase 5: Production Deployment

### Step 5.1: Deploy to Prod

1. Go to Actions → `deploy` → Run workflow
2. Inputs:
   - `target_env`: `prod`
   - `image_tag`: *empty* (uses main SHA, same images as dev)
3. **Approval required:** Review the plan summary in the approval screen
4. Approve
5. Wait for deployment to complete

### Step 5.2: Verify Production

```powershell
# Check prod outputs
Get-Content .deploy\prod\outputs.json | ConvertFrom-Json | Format-List

# Test prod agent
uv run python scripts\invoke_agent.py --env prod --user alice --prompt "Where is order 1042?"
```

---

## Phase 6: Post-Deployment Tasks

### Step 6.1: Clean Up Local Files

```powershell
# Remove old state files from local bootstrap/platform directories
Remove-Item infra\terraform\bootstrap\terraform.tfstate.backup -ErrorAction SilentlyContinue
Remove-Item infra\terraform\bootstrap\.terraform -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item infra\terraform\platform\.terraform -Recurse -Force -ErrorAction SilentlyContinue

# The main stack .terraform is git-ignored and will be recreated on next init
```

### Step 6.2: Update Documentation

Update the following files to reflect the new account:
- `README.md` (account references)
- `.kiro/steering/decisions.md`
- `.kiro/steering/tech.md`
- `.kiro/specs/strands-poc/design.md`
- Any deployment guide references to account 438750401181

(A separate task list for a follow-up model is provided below)

### Step 6.3: Optional: Enable Entra Federation

If Entra ID federation is needed:
1. Create new Entra app registration (redirect URI will be new Cognito domain)
2. Set environment variable `TF_VAR_ENTRA_CLIENT_SECRET` in GitHub `prod` environment
3. Update `sky-prod.tfvars`:
   ```hcl
   enable_entra = true
   entra_tenant_id = "<your-tenant-id>"
   entra_client_id = "<your-client-id>"
   ```
4. Redeploy: `deploy` workflow with `target_env = prod`

See `docs/12-entra-federation.md` for full setup.

### Step 6.4: Optional: Configure Cloudflare Tunnel

For the on-prem API simulation:
1. Install `cloudflared` on your dev machine
2. Create tunnel: `cloudflared tunnel create shopassist-onprem-dev`
3. Configure DNS: `onprem-dev.nalamone.com` → tunnel
4. Update `sky-dev.tfvars`:
   ```hcl
   enable_onprem = true
   onprem_api_base_url = "https://onprem-dev.nalamone.com"
   ```
5. Redeploy dev environment

---

## Phase 7: Verification Checklist

- [ ] Bootstrap bucket exists: `shopassist-tfstate-951885766260-us-east-1`
- [ ] Platform state file exists: `s3://<bucket>/platform.tfstate`
- [ ] 5 ECR repositories created and empty (or with 2 images each after deploy)
- [ ] GitHub OIDC provider exists (or reused existing)
- [ ] 3 GitHub CI roles exist with correct trust policies
- [ ] GitHub variables and environment variables updated
- [ ] Dev environment deploys successfully
- [ ] Dev smoke test passes (alice, bob, carol scenarios)
- [ ] Prod environment deploys successfully
- [ ] Prod smoke test passes
- [ ] `.deploy/dev/outputs.json` and `.deploy/prod/outputs.json` exist locally
- [ ] Hosted chat UI works: open `chat_ui_url` from outputs, sign in
- [ ] No resources remain in old account (N/A, account is suspended)

---

## Rollback Procedure

Since the old account is unreachable, there is **no rollback to the old account**. If a deployment to Sky fails:

### Rollback Within Sky Account

1. **Rollback to previous image:**
   ```bash
   # Find previous SHA in ECR
   aws ecr describe-images --repository-name shopassist-agent --profile sky \
     --query 'sort_by(imageDetails, &imagePushedAt)[-2].imageTags[0]'
   
   # Deploy that SHA
   # Actions → deploy → Run workflow with target_env + old image_tag
   ```

2. **Destroy a failed stack:**
   ```powershell
   cd infra\terraform
   terraform destroy -var-file=envs/sky-dev.tfvars -var image_tag=<any-valid-sha>
   ```

3. **Destroy everything (nuclear option):**
   ```powershell
   # Main stacks first
   terraform destroy -var-file=envs/sky-prod.tfvars -var image_tag=<sha>
   terraform destroy -var-file=envs/sky-dev.tfvars -var image_tag=<sha>
   
   # Then platform
   cd platform
   terraform destroy -var="create_oidc_provider=false"  # if provider was reused
   
   # Finally bootstrap
   cd ..\bootstrap
   terraform destroy
   ```

---

## Troubleshooting

### "Account ID mismatch" Error

**Symptom:**
```
Error: Account ID mismatch
  on providers.tf line X:
  Current account 123456789012 is not in allowed_account_ids: [951885766260]
```

**Cause:** Logged into wrong AWS account or profile.

**Fix:**
```powershell
# Check current identity
aws sts get-caller-identity --profile sky

# If wrong, re-login
aws sso login --profile sky

# Ensure env var is set
$env:AWS_PROFILE = "sky"
```

### "No model access" Error

**Symptom:**
Agent runtime creation fails with `AccessDeniedException` for model.

**Fix:**
1. Go to AWS Console → Bedrock → Model access
2. Request access to `Claude Haiku 4.5` in `us-east-1`
3. Wait for approval (usually instant for free tier)
4. Retry deployment

### "OIDC provider already exists" Error

**Symptom:**
```
Error: creating IAM OIDC Provider: EntityAlreadyExists
```

**Fix:**
```powershell
# Platform stack: set create_oidc_provider = false
terraform plan -var="create_oidc_provider=false" -out=tfplan
terraform apply tfplan
```

### "Reserved concurrency exceeded" Error

**Symptom:**
Lambda creation fails with unreserved concurrency error.

**Fix:**
Set `chat_relay_reserved_concurrency = null` in `sky-dev.tfvars`, redeploy.

### GitHub Actions: "Role cannot be assumed"

**Symptom:**
GitHub workflow fails at `configure-aws-credentials` step.

**Cause:** GitHub environment variables not updated with new role ARNs.

**Fix:**
1. Verify role ARN in Terraform outputs: `cd infra/terraform/platform && terraform output`
2. Update GitHub environment variables (Phase 3 above)
3. Re-run workflow

---

## Success Criteria

The migration is complete when:

1. ✅ All three Terraform stacks (bootstrap, platform, main) deploy cleanly in Sky account
2. ✅ GitHub Actions can plan and apply via OIDC (no stored AWS keys)
3. ✅ Dev and prod environments are independently deployable
4. ✅ Agent responds correctly in both environments
5. ✅ Access control works (alice = admin, bob = viewer, carol = blocked)
6. ✅ Hosted chat UI is accessible and functional
7. ✅ Documentation is updated to remove references to account 438750401181
8. ✅ Future account switches require only new `envs/<target>-*.tfvars` files

---

## Contact & Escalation

- Terraform state issues: Check S3 bucket, verify backend configs
- AWS access issues: Verify SSO login, check IAM role trust policies
- GitHub Actions issues: Check OIDC provider, role ARNs in environment variables
- Application issues: Check CloudWatch Logs for runtime/Lambda errors

---

## Appendix A: Account Switching in the Future

To add a new target account (e.g., `another-account-id`):

1. **Create environment configs:**
   ```
   infra/terraform/envs/another-dev.tfvars
   infra/terraform/envs/another-dev.backend.hcl
   infra/terraform/envs/another-prod.tfvars
   infra/terraform/envs/another-prod.backend.hcl
   ```

2. **Bootstrap the new account:**
   ```powershell
   cd infra/terraform/bootstrap
   AWS_PROFILE=another terraform init
   AWS_PROFILE=another terraform apply -var name_prefix=shopassist -var region=us-east-1
   ```

3. **Deploy platform:**
   ```powershell
   cd ../platform
   # Create platform/backend-another.hcl first
   AWS_PROFILE=another terraform init -backend-config=backend-another.hcl
   AWS_PROFILE=another terraform apply -var create_oidc_provider=true
   ```

4. **Update GitHub (or use separate repo):**
   - Either update existing environment variables
   - Or create new GitHub environments (`another-dev`, `another-prod`)

5. **Deploy main stack via GitHub Actions** with new backend config

---

## Appendix B: Files Created/Modified in This Migration

**New Files:**
- `infra/terraform/envs/sky-dev.tfvars`
- `infra/terraform/envs/sky-dev.backend.hcl`
- `infra/terraform/envs/sky-prod.tfvars`
- `infra/terraform/envs/sky-prod.backend.hcl`
- `infra/terraform/platform/backend-sky.hcl`
- `docs/MIGRATION-RUNBOOK.md`

**Modified Files:**
- `infra/terraform/providers.tf` (added `allowed_account_ids` safety guard)
- `infra/terraform/variables.tf` (added `account_id` variable)
- `infra/terraform/envs/prod.tfvars` (marked as deprecated, added old account_id)
- `infra/terraform/envs/prod.backend.hcl` (marked as deprecated)
- `infra/terraform/envs/dev.tfvars` (marked as deprecated, added old account_id)
- `infra/terraform/envs/dev.backend.hcl` (marked as deprecated)
- `infra/terraform/platform/backend.hcl` → renamed to `backend-old.hcl` (marked as deprecated)

**To Be Updated (by follow-up task):**
- `README.md`
- `.kiro/specs/strands-poc/design.md`
- `.kiro/steering/decisions.md`
- `.kiro/steering/tech.md`
- `.kiro/steering/agent-workflow.md`
- `docs/*.md` (all deployment guides)

---

**End of Runbook**
