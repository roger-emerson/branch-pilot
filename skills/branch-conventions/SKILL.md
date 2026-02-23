---
name: Branch Conventions
description: This skill activates when creating branches, discussing git branching strategy, naming conventions, or PR templates. Use when user mentions "branch name", "branching strategy", "git branch", "PR template", "commit message", or needs help with git workflow conventions.
version: 1.0.0
---

# Branch Conventions

Naming patterns, commit message standards, and PR templates for a consistent git workflow.

## Branch Naming

### Format

```
<type>/<short-description>
```

### Types

| Type | When to Use | Example |
|------|-------------|---------|
| `feature/` | New functionality, features, capabilities | `feature/user-auth` |
| `fix/` | Bug fixes, corrections | `fix/login-redirect-loop` |
| `chore/` | Maintenance, deps, tooling, config | `chore/upgrade-vite-6` |
| `hotfix/` | Urgent production fixes | `hotfix/api-timeout-500` |

### Naming Rules

1. **Lowercase only** — `feature/user-auth` not `feature/User-Auth`
2. **Hyphens for spaces** — `feature/user-auth` not `feature/user_auth`
3. **Short and descriptive** — max 50 chars total
4. **No issue numbers alone** — `fix/login-bug` not `fix/123`
5. **Present tense verbs** — `feature/add-search` not `feature/added-search`

### Common Mistakes

| Wrong | Right | Why |
|-------|-------|-----|
| `feat/auth` | `feature/auth` | Use full prefix |
| `Feature/auth` | `feature/auth` | Lowercase only |
| `feature/user_auth` | `feature/user-auth` | Use hyphens |
| `user-auth` | `feature/user-auth` | Prefix required |
| `feature/implement-the-new-authentication-system-with-oauth` | `feature/oauth-auth` | Too long |

## Commit Messages

### Format

```
<type>: <short description>

<optional body>

<optional footer>
```

### Types

| Type | Purpose |
|------|---------|
| `feat` | New feature |
| `fix` | Bug fix |
| `refactor` | Code restructuring (no behavior change) |
| `style` | Formatting, whitespace (no logic change) |
| `docs` | Documentation only |
| `test` | Adding or updating tests |
| `chore` | Tooling, deps, config |
| `perf` | Performance improvement |

### Rules

1. **Imperative mood** — "Add auth" not "Added auth" or "Adds auth"
2. **No period at end** — "Add user authentication" not "Add user authentication."
3. **50 char subject line** — Wrap body at 72 chars
4. **Capitalize first word** — "Add auth" not "add auth"

### Examples

```
feat: Add user authentication with JWT

Implement login/logout endpoints using JWT tokens stored in
HTTP-only cookies. Includes refresh token rotation.

Closes #42
```

```
fix: Prevent redirect loop on expired sessions

The login page was redirecting back to itself when the session
cookie existed but was expired. Now checks token validity before
redirecting.
```

```
chore: Upgrade Vite to v6 and update config
```

## PR Templates

### Standard PR

```markdown
## Summary

[1-3 bullet points describing what this PR does]

## Changes

- [File or area]: [What changed and why]
- [File or area]: [What changed and why]

## Test Plan

- [ ] TypeScript compiles (`npm run typecheck`)
- [ ] Build succeeds (`npm run build`)
- [ ] [Feature-specific test steps]

## Screenshots (if UI changes)

[Before/after screenshots]
```

### Hotfix PR

```markdown
## Hotfix: [Brief description]

**Severity:** [Critical / High]
**Impact:** [What users are affected]
**Root cause:** [Why this happened]

## Fix

[What this PR does to resolve the issue]

## Verification

- [ ] Tested locally
- [ ] Deployed to development
- [ ] [Specific verification steps]

## Post-mortem

- [ ] Root cause documented
- [ ] Prevention measures identified
```

## Branch Lifecycle

```
main ─────────────────────────────────────── main
  │                                            ↑
  └─ feature/user-auth ── commits ── PR ── merge
     (create)              (develop)  (review) (done)
```

### Standard Flow

1. **Create** from `main`: `git checkout -b feature/user-auth`
2. **Develop** with atomic commits
3. **Push** and create PR
4. **Review** and address feedback
5. **Merge** via squash or merge commit
6. **Clean up** the branch

### Hotfix Flow

1. **Create** from `main`: `git checkout -b hotfix/api-timeout`
2. **Fix** with minimal, targeted changes
3. **Push** immediately
4. **Fast-track review** (skip staging if critical)
5. **Merge** to `main` ASAP

## Integration with Other Plugins

- **cicd-standards** — `/ship` checks compliance before pushing
- **deploy-watch** — `/ship` starts `/watch` after pushing
- **project-context** — Phase changes can trigger `/context-sync`

## References

- `/branch` command — Create branches with convention enforcement
- `/ship` command — Pre-push checks and deployment
- `/phase` command — Current phase detection
- `workflow-phases` skill — Phase definitions
