# AGENTS.md

This workspace is **Kiro-compatible**. All project instructions, specs, and tasks live in `.kiro/`, the single source of truth for Kiro, Claude Code, and Antigravity CLI. Don't duplicate rules here—edit the `.kiro` files instead.

## Always-loaded project rules (READ THESE FIRST)
Before planning or writing any code, read all of the following steering files:
- `.kiro/steering/agent-workflow.md`
- `.kiro/steering/product.md`
- `.kiro/steering/tech.md`
- `.kiro/steering/structure.md`
- `.kiro/steering/ux-standards.md`
- `.kiro/steering/decisions.md`

## Spec (read when working on a task)
- Requirements: `.kiro/specs/strands-poc/requirements.md`
- Design and contracts: `.kiro/specs/strands-poc/design.md`
- **Production delivery plan:** `.kiro/specs/prod-deploy/prod-deploy-pipeline.md`
- **Tasks (current work queue):** `.kiro/specs/prod-deploy/prod-deploy-tasks.md` (the original `.kiro/specs/strands-poc/tasks.md` is complete—do not use it as the active queue)

## Antigravity CLI specifics
- "Next task" / "continue" means: follow `.kiro/steering/agent-workflow.md`. Pick the first unchecked task (`- [ ]`) in `.kiro/specs/prod-deploy/prod-deploy-tasks.md`, implement it, verify it, and tick it (`- [x]`).
- Use `uv run` for all Python execution, tests, and scripts.
- Local reference dumps (Terraform provider schema, boto3 operation list) are in `.ref/` (git-ignored)—check there first instead of guessing provider or SDK schemas.
