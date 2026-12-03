# Migration Handoff: Mechanical Update Tasks

This document lists the remaining mechanical tasks after the core migration infrastructure is in place. These tasks involve updating documentation and references to the old account ID throughout the repository.

## Context

- **Old Account ID:** `438750401181` (suspended, unreachable)
- **New Account ID:** `951885766260` ("Sky is the Limit")
- **Account-agnostic pattern:** Most documentation should reference the account ID generically as `<account>` or through variables, but some hardcoded references exist for clarity.

---

## Task 1: Update README.md

**File:** `README.md`

**Changes Required:**

1. **Line 96** (and similar in Quick Start section):
   - Current: "Accounts: everything is deployed to `438750401181`; local commands against it use `AWS_PROFILE=personal`, per command."
   - Change to: "Accounts: initially deployed to Sky account `951885766260` (profile `sky`); local commands use `AWS_PROFILE=sky` per command. The repo supports multiple target accounts via separate `envs/<target>-*.tfvars` configs."

2. **Quick start LOCAL section** (~line 50-60):
   - Add note: "Ensure your AWS credentials have access to invoke Bedrock in `us-east-1`."
   - No account ID change needed (generic)

3. **Deploy to AWS section** (~line 90-110):
   - Update: "Terraform layout, one-time setup and local commands: [docs/04-deploy-terraform.md](docs/04-deploy-terraform.md). Current target: Sky account `951885766260`, profile `sky`."

4. **Bottom of README** (cost/architecture sections):
   - Review for any hardcoded account references
   - Replace with generic `<account>` or variable references

**Verification:**
```powershell
# Check no old account references remain
Select-String -Path README.md -Pattern "438750401181"
# Should return 0 matches
```

---

## Task 2: Update .kiro/specs/strands-poc/design.md

**File:** `.kiro/specs/strands-poc/design.md`

**Changes Required:**

1. **Line 19** (Naming table, Region/account row):
   - Current: `us-east-1` (variable), deploy account `438750401181` (from caller identity)
   - Change to: `us-east-1` (variable), deploy account `<account from tfvars>` (from caller identity)
   - Add note: "Current target: `951885766260` (Sky), configured in `envs/sky-*.tfvars`."

2. **Throughout the document:**
   - Search for every occurrence of `438750401181`
   - Replace with `<account>` or `${account_id}` (Terraform variable notation)
   - Examples:
     - Bucket names: `shopassist-<env>-artifacts-<account>-<region>`
     - ARNs: `arn:aws:...:${account_id}:...`

3. **Section 1 (Naming) note:**
   - Add: "The account_id variable (required, no default) ensures deployments fail if AWS credentials are for the wrong account (safety guard)."

4. **Section 11 (Delivery) account reference:**
   - Update: "Applies to the target account specified in `envs/<target>-<env>.tfvars`. Current targets: `sky-dev` and `sky-prod` in account `951885766260`."

**Verification:**
```powershell
Select-String -Path .kiro\specs\strands-poc\design.md -Pattern "438750401181"
# Should return 0 matches
```

---

## Task 3: Update .kiro/steering/decisions.md

**File:** `.kiro/steering/decisions.md`

**Changes Required:**

1. **Line 11** (boto3 deployment decision superseded note):
   - Update: "The live boto3 stack in account `438750401181` was torn down; the account is now suspended."

2. **Lines 27-28** (Production delivery section):
   - Current: "AWS profile `personal` (account 438750401181)"
   - Change to: "AWS profile `sky` (account 951885766260) for the current deployment. The repo supports multiple accounts via `envs/<target>-*.tfvars` configs."

3. **Any other references:**
   - Replace `personal` profile with `sky` where it refers to the deploy account
   - Clarify: "`personal` profile was for the old suspended account; use `sky` profile for current deploys."

**Verification:**
```powershell
Select-String -Path .kiro\steering\decisions.md -Pattern "438750401181"
Select-String -Path .kiro\steering\decisions.md -Pattern "personal" -Context 1,1
# Review matches for profile context
```

---

## Task 4: Update .kiro/steering/tech.md

**File:** `.kiro/steering/tech.md`

**Changes Required:**

1. **Line 10** (Environments line):
   - Current: "Environments: `dev` and `prod` defined, `prod` deployed (account 438750401181, AWS profile `personal` per command; never for the Claude session)."
   - Change to: "Environments: `dev` and `prod` defined, initially deployed to Sky account 951885766260, AWS profile `sky` per command (never for the Claude session). Multi-account support via `envs/<target>-*.tfvars`."

**Verification:**
```powershell
Select-String -Path .kiro\steering\tech.md -Pattern "438750401181"
Select-String -Path .kiro\steering\tech.md -Pattern "personal"
```

---

## Task 5: Update .kiro/steering/agent-workflow.md

**File:** `.kiro/steering/agent-workflow.md`

**Changes Required:**

1. **Line 8** (AWS profile note):
   - Current: "AWS: use the profile `personal` per command for the app's resources and deploys (account 438750401181)."
   - Change to: "AWS: use the profile `sky` per command for the app's resources and deploys (account 951885766260 for current deployment)."

**Verification:**
```powershell
Select-String -Path .kiro\steering\agent-workflow.md -Pattern "438750401181"
Select-String -Path .kiro\steering\agent-workflow.md -Pattern "personal"
```

---

## Task 6: Update .kiro/specs/prod-deploy/*.md

**Files:**
- `.kiro/specs/prod-deploy/prod-deploy-pipeline.md`
- `.kiro/specs/prod-deploy/prod-deploy-tasks.md`

**Changes Required:**

1. **prod-deploy-pipeline.md:**
   - Lines 12, 20, 24, 90, 154, 303, 305: All references to `438750401181`
   - Replace with: `951885766260` where it refers to the current target, or `<account>` for generic references
   - Update profile references from `personal` to `sky`

2. **prod-deploy-tasks.md:**
   - Lines 7, 30, 37, 93: Account ID references
   - Update to `951885766260` or mark as "account-specific: use `${account_id}` variable"

**Pattern:**
- If the reference is example/documentation: use `<account>` or `${account_id}`
- If the reference is specific to current deployment: use `951885766260`
- If the reference is about the OLD deployment: add "(suspended account)" suffix

**Verification:**
```powershell
Select-String -Path .kiro\specs\prod-deploy\*.md -Pattern "438750401181"
# Review each match for context
```

---

## Task 7: Update docs/*.md (All Deployment Documentation)

**Files to review (in order):**
1. `docs/04-deploy-terraform.md`
2. `docs/10-ci-cd.md`
3. `docs/12-entra-federation.md`
4. `docs/deployment-blueprint.md`
5. Any other docs with AWS account references

**Changes Required for each:**

1. **Replace account ID references:**
   - `438750401181` → `951885766260` (where specific)
   - Or → `<account>` / `${account_id}` (where generic)

2. **Replace profile references:**
   - `AWS_PROFILE=personal` → `AWS_PROFILE=sky`
   - Or → `AWS_PROFILE=<your-profile>` (where generic)

3. **Update state bucket examples:**
   - `shopassist-tfstate-438750401181-us-east-1` → `shopassist-tfstate-951885766260-us-east-1`
   - Or → `shopassist-tfstate-<account>-<region>`

4. **Update backend config examples:**
   - `envs/prod.backend.hcl` → `envs/sky-prod.backend.hcl` (where showing current setup)
   - Add note: "For multi-account: use `envs/<target>-<env>.backend.hcl`"

**Specific files:**

**docs/04-deploy-terraform.md:**
- Section on "Terraform layout": Add multi-account note
- Bootstrap commands: Update profile to `sky`
- Backend config examples: Use `sky-prod.backend.hcl` and `sky-dev.backend.hcl`
- Section 4 "Getting .deploy/env on your machine": Update account ID

**docs/10-ci-cd.md:**
- Lines 16+: Account ID references in CI/CD section
- Role ARN examples: Update account ID
- OIDC trust policy examples: Update account ID

**docs/12-entra-federation.md:**
- Line 31+: Account references
- Cognito domain examples: `shopassist-prod-951885766260`

**Verification for each file:**
```powershell
Select-String -Path docs\<filename>.md -Pattern "438750401181"
Select-String -Path docs\<filename>.md -Pattern "personal" -Context 1,1
# Review each match
```

---

## Task 8: Update .worktrees/* (If Present)

**Note:** The `.worktrees/hosted-chat-ui/` directory appears to be a git worktree with duplicate files.

**Decision:**
- If the worktree is active and needed: Apply all changes above to files within it
- If the worktree is stale: Remove it entirely

**Command to check:**
```powershell
git worktree list
```

**If listed and stale:**
```powershell
git worktree remove hosted-chat-ui
```

**If listed and active:**
- Apply Tasks 1-7 to the corresponding files in `.worktrees/hosted-chat-ui/`

---

## Task 9: Verify No Hardcoded ECR References

**Goal:** Ensure no hardcoded ECR registry URLs with old account ID.

**Check:**
```powershell
# Search for ECR URLs
Select-String -Path *.yml,*.yaml,*.md,*.tf -Recurse -Pattern "438750401181.dkr.ecr" | Select-Object Path, LineNumber, Line

# Should return 0 matches
```

**If found:** Replace with:
- In Terraform: Use `data.aws_caller_identity.current.account_id` (already done in `main.tf`)
- In docs: Use `<account>.dkr.ecr.<region>.amazonaws.com` or `${AWS_ACCOUNT_ID}.dkr.ecr.<region>.amazonaws.com`

---

## Task 10: Verify No Hardcoded ARNs

**Goal:** Ensure no ARNs with hardcoded old account ID.

**Check:**
```powershell
# Search for ARNs with old account
Select-String -Path *.yml,*.yaml,*.md,*.tf -Recurse -Pattern "arn:aws:[^:]+:[^:]*:438750401181:" | Select-Object Path, LineNumber

# Should return 0 matches (or only in deprecated old config files)
```

**Allowed matches:**
- `infra/terraform/envs/prod.tfvars` (marked deprecated)
- `infra/terraform/envs/dev.tfvars` (marked deprecated)
- `infra/terraform/envs/prod.backend.hcl` (marked deprecated)
- `infra/terraform/envs/dev.backend.hcl` (marked deprecated)
- `infra/terraform/platform/backend-old.hcl` (marked deprecated)

**If found elsewhere:** Update to use variables or mark as example with `<account>`.

---

## Task 11: Update GitHub Actions Workflows (If Needed)

**Files:**
- `.github/workflows/deploy.yml`
- `.github/workflows/ci.yml`
- `.github/workflows/destroy.yml`
- `.github/workflows/build.yml`

**Review for:**
1. Hardcoded account IDs: Should use GitHub variables (`${{ vars.AWS_PLAN_ROLE }}`)
2. Hardcoded backend configs: Should use `envs/${TARGET_ENV}.backend.hcl` (generic)
3. Comments mentioning account: Update to multi-account approach

**Likely changes:**
- **deploy.yml:** Add note about sky-dev/sky-prod configs
  - Example: "For Sky account: use `envs/sky-prod.backend.hcl` and `envs/sky-prod.tfvars`"
  - Or make target selection via input (advanced)

**Check:**
```powershell
Select-String -Path .github\workflows\*.yml -Pattern "438750401181"
# Should return 0 matches
```

**Advanced (optional):** Modify deploy.yml to accept a `target_account` input (e.g., `sky`, `another`) and construct backend config dynamically:
```yaml
-backend-config=envs/${{ inputs.target_account }}-${{ inputs.target_env }}.backend.hcl
-var-file=envs/${{ inputs.target_account }}-${{ inputs.target_env }}.tfvars
```

This is optional and can be deferred.

---

## Task 12: Update scripts/*.py (If Needed)

**Files to review:**
- `scripts/invoke_agent.py`
- `scripts/demo_access.py`
- `scripts/chat_ui.py`
- Any script that references account-specific resources

**Check:**
1. Hardcoded account IDs: Should read from `.deploy/<env>/outputs.json`
2. Hardcoded profile `personal`: Should use `sky` or accept `--profile` arg
3. Comments mentioning old account: Update

**Verification:**
```powershell
Select-String -Path scripts\*.py -Pattern "438750401181"
Select-String -Path scripts\*.py -Pattern "personal" -Context 2,2
# Review matches for hard-coded profile vs. documentation
```

**Likely findings:**
- Comments explaining profiles: Update to `sky` for current deployment
- If scripts have hardcoded `--profile personal`: Change to `--profile sky` as default

---

## Task 13: Final Comprehensive Search

**Goal:** Catch any remaining references.

**Commands:**
```powershell
# Search entire repo (excluding .git, .terraform, node_modules, .venv)
Get-ChildItem -Path . -Recurse -File | 
  Where-Object { $_.FullName -notmatch '\\(\.git|\.terraform|node_modules|\.venv|__pycache__)\\' } |
  Select-String -Pattern "438750401181" |
  Select-Object Path, LineNumber |
  Sort-Object Path -Unique

# Should return only the deprecated config files marked in Task 10 above
```

**For each unexpected match:**
- Assess if it's documentation, code, or config
- Update according to context (see tasks above)

---

## Task 14: Validation & Formatting

After all updates:

1. **Format Terraform files:**
   ```powershell
   cd infra\terraform
   terraform fmt -recursive
   ```

2. **Validate Terraform:**
   ```powershell
   # Bootstrap
   cd bootstrap
   terraform init
   terraform validate
   
   # Platform
   cd ..\platform
   terraform init -backend-config=backend-sky.hcl
   terraform validate
   
   # Main (requires image_tag)
   cd ..
   terraform init -backend-config=envs\sky-dev.backend.hcl
   terraform validate -var-file=envs\sky-dev.tfvars -var image_tag=0000000000000000000000000000000000000000
   ```

3. **Check Markdown links:**
   - Use a tool or manually verify internal doc links work
   - Especially in README.md and MIGRATION-RUNBOOK.md

4. **Run unit tests:**
   ```powershell
   uv run pytest -q
   ```

---

## Task 15: Commit All Changes

After completing tasks 1-14:

```powershell
# Check what changed
git status

# Stage all updated files
git add .

# Commit with detailed message
git commit -m "Complete migration documentation updates for Sky account

Updates all references from old account 438750401181 (suspended) to new
account 951885766260 (Sky). Changes:

- README.md: account ID and profile references
- design.md: generic account references, current target noted
- steering/*.md: profile updates (personal -> sky)
- prod-deploy specs: account ID updates
- docs/*.md: all deployment guides updated
- Verified no hardcoded account IDs remain in code
- Terraform validated in all three stacks

All old account files marked as deprecated. Multi-account switching
documented in MIGRATION-RUNBOOK.md."

# Push
git push origin <branch-name>
```

---

## Verification Checklist

After completing all tasks:

- [ ] No matches for `438750401181` except in deprecated config files
- [ ] No matches for profile `personal` in instructions (only as historical reference)
- [ ] All documentation uses `sky` profile or generic `<profile>` placeholder
- [ ] Terraform validates in bootstrap, platform, and main stacks
- [ ] README.md updated with current account
- [ ] design.md uses generic `<account>` or current target
- [ ] All steering files updated
- [ ] All docs/ guides updated
- [ ] GitHub Actions workflows reviewed (no hardcoded accounts)
- [ ] Scripts use correct profile or read from outputs
- [ ] `terraform fmt` applied to all .tf files
- [ ] Unit tests pass
- [ ] Git history is clean (all changes committed)

---

## Estimated Effort

- **Task 1-7** (Documentation updates): ~2-3 hours
- **Task 8-11** (Code/config verification): ~1 hour
- **Task 12-13** (Scripts & final search): ~1 hour
- **Task 14** (Validation): ~30 minutes
- **Task 15** (Commit): ~15 minutes

**Total: ~5 hours** for a methodical, careful update.

---

## Notes for the Follow-Up Model

- **Be literal:** When replacing account IDs, verify the context. Some should become `<account>`, some `951885766260`, some `${account_id}`.
- **Preserve formatting:** Maintain markdown tables, code blocks, and indentation.
- **Test as you go:** After updating a Terraform file, run `terraform validate` before moving on.
- **Don't skip verification:** The `Select-String` commands catch regressions.
- **Ask if unsure:** Some references might be intentionally historical (e.g., "we migrated from X"). Preserve those with "(old suspended account)" notes.

---

**End of Handoff Tasks**
