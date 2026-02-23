---
name: phase
description: Show current development phase and suggest what to do next
allowed-tools:
  - Bash
  - Read
  - Glob
  - Grep
---

# Phase Command

Reads the current git state — branch name, commits, changed files, CI status — and determines which development phase you're in. Suggests the next action.

## Phases

```
plan → design → develop → ship → monitor → done
```

| Phase | How It's Detected | Next Action |
|-------|------------------|-------------|
| **plan** | New branch, 0 commits ahead of base | Write your plan, start coding |
| **design** | Storybook files changed, no production components yet | Create stories with `/design story` |
| **develop** | Source files changed, commits ahead of base | Keep coding, run tests |
| **ship** | Changes committed, not pushed (or push needed) | Run `/ship` to deploy |
| **monitor** | Pushed, CI running or recently completed | Check with `/watch-status` |
| **done** | CI passed, branch merged or PR approved | Merge PR, clean up branch |

## Implementation Steps

### Step 1: Gather Git State

```bash
# Current branch
BRANCH=$(git branch --show-current)

# Commits ahead of main
AHEAD=$(git rev-list --count main..HEAD 2>/dev/null || echo 0)

# Changed files (staged + unstaged)
CHANGED=$(git status --porcelain | wc -l | tr -d ' ')

# Unpushed commits
UNPUSHED=$(git rev-list --count @{upstream}..HEAD 2>/dev/null || echo 0)

# Files changed in this branch vs main
FILES_CHANGED=$(git diff --name-only main...HEAD 2>/dev/null)
```

### Step 2: Check CI Status (If Available)

```bash
# Latest workflow run for this branch (requires gh CLI)
gh run list --branch "$BRANCH" --limit 1 --json status,conclusion 2>/dev/null
```

### Step 3: Determine Phase

Apply detection rules in order:

**PLAN** — Branch exists but no commits yet
```
AHEAD == 0 && CHANGED == 0
```

**DESIGN** — Story files are being created/modified
```
FILES_CHANGED contains "*.stories.tsx" && no production component changes
```

**DEVELOP** — Source code is being written
```
AHEAD > 0 || CHANGED > 0
```

**SHIP** — Changes are ready to push
```
CHANGED == 0 && UNPUSHED > 0
```
Or: changes committed but not pushed.

**MONITOR** — Code has been pushed, CI is running
```
UNPUSHED == 0 && CI status == "in_progress"
```

**DONE** — CI passed, nothing left to do
```
UNPUSHED == 0 && CI status == "completed" && CI conclusion == "success"
```

### Step 4: Display Phase

```markdown
## Phase: DEVELOP

**Branch:** feature/user-auth
**Commits ahead of main:** 4
**Files changed:** 7
**Unpushed commits:** 2

### Changed Files
- src/components/LoginForm.tsx (new)
- src/components/LoginForm.stories.tsx (new)
- src/lib/auth.ts (modified)
- src/app/api/auth/route.ts (new)
- ...

### What to Do Next

You have unpushed commits. When ready:
- Run `/ship` to typecheck, build, push, and deploy
- Or keep developing and ship later

### Phase Progress
```
[x] plan
[x] design
[>] develop  ← you are here
[ ] ship
[ ] monitor
[ ] done
```
```

### Phase-Specific Suggestions

**PLAN:**
```
You're on a fresh branch with no changes yet.

Suggestions:
- Plan your implementation approach
- Use `/design reference` if building UI components
- Start coding when ready
```

**DESIGN:**
```
You're creating Storybook stories.

Suggestions:
- Use `/design story` to create more stories
- Use `/design component` to build production components from stories
- Move to DEVELOP when stories are approved
```

**DEVELOP:**
```
Active development — [N] files changed, [N] commits.

Suggestions:
- Run `npm run typecheck` to check for errors
- Run `npm run build` to verify build
- Use `/ship` when ready to deploy
```

**SHIP:**
```
Changes are committed and ready to push.

Run `/ship` to:
1. Typecheck
2. Build
3. Push
4. Watch deployment
```

**MONITOR:**
```
Code pushed. CI is running.

- Use `/watch` for live monitoring
- Use `/watch-status` for a quick check
```

**DONE:**
```
CI passed. Deployment successful.

Next steps:
- Create a PR: `gh pr create`
- Or merge directly if on a deploy branch
- Clean up: `git branch -d feature/user-auth`
```

## See Also

- `/branch` — Create a new branch
- `/ship` — Pre-push checklist and deploy
- `workflow-phases` skill — Phase definitions
