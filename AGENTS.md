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
- Requirements: `.kiro/specs/clinic-platform/requirements.md`
- Design: `.kiro/specs/clinic-platform/design.md`
- **Tasks (work queue):** `.kiro/specs/clinic-platform/tasks.md`

## Antigravity CLI specifics
- "Next task" / "continue" means: follow `.kiro/steering/agent-workflow.md`. Pick the first unchecked task (`- [ ]`) in `.kiro/specs/clinic-platform/tasks.md`, implement it, verify it, and tick it (`- [x]`).
- Docker Desktop is available. Use `docker compose` for Postgres and integration tests.
- Playwright MCP is available (if configured in Antigravity). Use it to verify every UI task (phone 390×844, desk 1440×900, TV 1920×1080) and for touch audits at checkpoints.
- Original source documents (`requirement-design/*.docx`) are binary. Always use the markdown spec files in `.kiro/specs/` instead.
