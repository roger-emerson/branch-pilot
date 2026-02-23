---
name: branch
description: Create a new branch with naming convention enforcement and tracking setup
argument-hint: "<type/name> (e.g., feature/user-auth, fix/login-bug)"
allowed-tools:
  - Bash
  - Read
  - AskUserQuestion
---

# Branch Command

Create a new git branch with enforced naming conventions and proper upstream tracking.

## Naming Convention

All branches must follow the pattern: `<type>/<short-description>`

| Prefix | Usage | Example |
|--------|-------|---------|
| `feature/` | New functionality | `feature/user-auth` |
| `fix/` | Bug fixes | `fix/login-redirect` |
| `chore/` | Maintenance, deps, tooling | `chore/upgrade-deps` |
| `hotfix/` | Urgent production fixes | `hotfix/api-timeout` |

## Implementation Steps

### Step 1: Parse the Argument

If a branch name is provided, validate it against the naming convention.

**Valid:** `feature/user-auth`, `fix/login-bug`, `chore/update-deps`, `hotfix/api-500`

**Invalid patterns to reject:**
- No prefix: `user-auth` → "Branch name must start with feature/, fix/, chore/, or hotfix/"
- Wrong prefix: `feat/user-auth` → "Use 'feature/' not 'feat/'"
- Spaces: `feature/user auth` → "Use hyphens, not spaces"
- Uppercase: `feature/UserAuth` → "Use kebab-case: feature/user-auth"

If no argument, ask:

```
AskUserQuestion:
  "What type of branch?"
  Options:
  - feature — New functionality
  - fix — Bug fix
  - chore — Maintenance/tooling
  - hotfix — Urgent production fix
```

Then ask for a short description and construct the branch name.

### Step 2: Check Current State

```bash
# Ensure we're on a clean working tree
git status --porcelain

# Get current branch (usually main or development)
git branch --show-current

# Fetch latest
git fetch origin
```

If there are uncommitted changes, warn:
> You have uncommitted changes. Stash them first? [Yes / No / Cancel]

If yes:
```bash
git stash push -m "branch-pilot: auto-stash before creating [branch-name]"
```

### Step 3: Create the Branch

```bash
# Create from latest main (or current branch if user prefers)
git checkout -b <branch-name>
```

### Step 4: Set Up Tracking

```bash
# Push to remote and set upstream
git push -u origin <branch-name>
```

### Step 5: Report

```markdown
## Branch Created

**Branch:** `feature/user-auth`
**Based on:** `main` (at commit abc1234)
**Remote:** tracking `origin/feature/user-auth`
**Phase:** plan

**Current workflow phase: PLAN**

Next steps:
1. Plan your implementation
2. Use `/phase` to check your progress
3. Use `/ship` when ready to deploy
```

## Error Handling

**Branch already exists:**
> Branch `feature/user-auth` already exists. Switch to it? [Yes / No]

**Not a git repo:**
> Not inside a git repository. Initialize one first with `git init`.

**No remote:**
> No remote configured. Branch created locally. Add a remote with `git remote add origin <url>`.

## See Also

- `/phase` — Check current development phase
- `/ship` — Pre-push checklist and deploy
- `branch-conventions` skill — Naming patterns and standards
