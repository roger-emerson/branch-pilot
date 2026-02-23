---
name: ship
description: Pre-push checklist (typecheck, build), commit, push, and start deployment watch
argument-hint: "[--skip-watch] [--message \"commit message\"]"
allowed-tools:
  - Bash
  - Read
  - Glob
  - Grep
  - Task
  - AskUserQuestion
---

# Ship Command

The "big button" — runs pre-push quality checks, creates a commit if needed, pushes to remote, and starts deployment monitoring. One command to go from local changes to deployed code.

## What It Does

```
/ship
  ├── 1. Check for uncommitted changes
  ├── 2. Run typecheck (npm run typecheck)
  ├── 3. Run build (npm run build)
  ├── 4. Create commit (if unstaged changes)
  ├── 5. Push to remote
  └── 6. Start /watch (unless --skip-watch)
```

## Implementation Steps

### Step 1: Pre-Flight Check

```bash
# Get current branch
BRANCH=$(git branch --show-current)

# Verify we're not on main/production directly
# (should be on a feature/fix/chore/hotfix branch)
```

If on `main` or `master`:
> You're on the main branch. Ship is designed for feature branches. Create a branch first with `/branch`.

Show current state:
```bash
git status --short
git log --oneline -3
```

### Step 2: Quality Gate — Typecheck

```bash
npm run typecheck
```

**On success:** Continue to next step.

**On failure:** Stop and show errors.
```markdown
## Ship Blocked — TypeScript Errors

Typecheck failed. Fix these errors before shipping:

[TypeScript error output]

Run `npm run typecheck` to see all errors.
```

Do NOT proceed past a failed typecheck.

### Step 3: Quality Gate — Build

```bash
npm run build
```

**On success:** Continue to next step.

**On failure:** Stop and show errors.
```markdown
## Ship Blocked — Build Failed

Build failed. Fix before shipping:

[Build error output]
```

### Step 4: Commit (If Needed)

Check for uncommitted changes:

```bash
git status --porcelain
```

If there are changes:

1. Show what will be committed:
   ```bash
   git diff --stat
   git diff --staged --stat
   ```

2. Ask for commit message (or use `--message` argument):
   ```
   AskUserQuestion:
     "Commit message for these changes?"
     (free text input)
   ```

3. Stage and commit:
   ```bash
   git add -A
   git commit -m "[user's message]"
   ```

If no changes and no new commits to push:
> Nothing to ship. No uncommitted changes and branch is up to date with remote.

### Step 5: Push

```bash
git push origin $(git branch --show-current)
```

If push fails (e.g., rejected):
```markdown
## Push Failed

Remote has changes not in your local branch. Pull first:

```bash
git pull --rebase origin [branch]
```

Then run `/ship` again.
```

### Step 6: Watch (Unless --skip-watch)

If deploy-watch plugin is available:
> Deployment pushed. Starting watch...

Then offer to monitor:
```
AskUserQuestion:
  "Push successful. Watch the deployment?"
  Options:
  - Yes — Monitor with /watch
  - Quick check — One-shot with /watch-status
  - No — Skip monitoring
```

If deploy-watch is not installed, show:
```markdown
## Shipped

**Branch:** feature/user-auth
**Commit:** abc1234 — "Add user authentication"
**Pushed to:** origin/feature/user-auth

Check deployment at:
  https://github.com/[owner]/[repo]/actions
```

### Step 7: Summary

```markdown
## Shipped Successfully

**Branch:** feature/user-auth
**Checks passed:**
  - typecheck: passed
  - build: passed
**Commit:** abc1234 — "Add user authentication"
**Pushed:** origin/feature/user-auth
**Deploy:** watching... (use /watch-status to check)

**Phase:** SHIP → MONITOR
```

## Flags

| Flag | Effect |
|------|--------|
| `--skip-watch` | Skip deployment monitoring after push |
| `--message "msg"` | Use this commit message instead of asking |

## Error Handling

**No package.json:**
> No package.json found. Cannot run typecheck or build checks.
> Push anyway? [Yes / No]

**No typecheck script:**
> No `typecheck` script in package.json. Skipping typecheck.
> Consider adding: `"typecheck": "tsc --noEmit"`

**No build script:**
> No `build` script in package.json. Skipping build check.

## See Also

- `/branch` — Create a new branch
- `/phase` — Check current development phase
- `/watch` — Monitor deployment (from deploy-watch plugin)
- `workflow-phases` skill — Phase definitions
