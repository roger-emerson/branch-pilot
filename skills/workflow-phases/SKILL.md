---
name: Workflow Phases
description: This skill activates when discussing development workflow phases, determining what phase a branch is in, or planning the progression from planning through deployment. Use when user mentions "phase", "workflow stage", "what's next", "development lifecycle", or needs guidance on what step comes next in their branch workflow.
version: 1.0.0
---

# Workflow Phases

Six phases that every branch moves through, from creation to completion.

## Phase Overview

```
plan → design → develop → ship → monitor → done
```

| Phase | Duration | Key Activity | Exit Criteria |
|-------|----------|-------------|---------------|
| **plan** | Minutes–hours | Define scope, plan approach | Clear implementation plan |
| **design** | Hours | Create Storybook stories, define component API | Stories approved |
| **develop** | Hours–days | Write production code, tests | Code complete, tests pass |
| **ship** | Minutes | Typecheck, build, push, deploy | Successfully deployed |
| **monitor** | Minutes–hours | Watch CI, verify deployment | CI green, no errors |
| **done** | Minutes | Create PR, merge, clean up | Branch merged |

## Phase 1: Plan

### What Happens
- Define what this branch will accomplish
- Identify files to create or modify
- Choose approach and architecture

### Detection Signals
- Branch just created (0 commits ahead of main)
- No changed files
- No story files or source changes

### Suggested Actions
- Write down the plan (in a comment, issue, or just tell Claude)
- Identify components needed (triggers design phase)
- Jump straight to develop if no UI work needed

### Relevant Plugins
- None required — planning is thinking

## Phase 2: Design

### What Happens
- Browse references for UI inspiration
- Create Storybook stories for each component
- Define component APIs and variants
- Get visual approval before building

### Detection Signals
- Story files (`*.stories.tsx`) created or modified
- No production component files changed yet
- Storybook is configured in the project

### Suggested Actions
- `/design reference` — Find component patterns on 21st.dev
- `/design story` — Create CSF3 stories with interaction tests
- `/design-tokens` — Check design token alignment
- Review in Storybook: `npm run storybook`

### Exit to Develop
Stories are approved and ready for production implementation.

### Relevant Plugins
- **design-forge** — Reference scouting, story building

### Skip Condition
Not all branches have a design phase. API-only changes, bug fixes, and config changes skip directly to develop.

## Phase 3: Develop

### What Happens
- Write production code
- Build components from approved stories
- Write tests
- Iterate on implementation

### Detection Signals
- Source files (`.ts`, `.tsx`) changed
- Commits ahead of main
- May have both committed and uncommitted changes

### Suggested Actions
- `/design component` — Build component from existing story
- Run typecheck: `npm run typecheck`
- Run tests: `npm run test`
- Run build: `npm run build`
- Keep committing atomic changes

### Exit to Ship
All code written, typecheck passes, build succeeds, tests pass.

### Relevant Plugins
- **design-forge** — Component assembly from stories
- **project-context** — `/context-sync` if docs need updating

## Phase 4: Ship

### What Happens
- Final quality checks (typecheck, build)
- Create commit for any remaining changes
- Push to remote
- Deployment triggers automatically

### Detection Signals
- All changes committed
- Unpushed commits exist
- OR: explicitly running `/ship`

### Suggested Actions
- `/ship` — The big button: typecheck → build → commit → push → watch

### Exit to Monitor
Push successful, CI workflow started.

### Relevant Plugins
- **branch-pilot** — `/ship` command
- **cicd-standards** — Compliance check before push

## Phase 5: Monitor

### What Happens
- Watch GitHub Actions workflow run
- Verify deployment succeeds
- Diagnose failures if they occur

### Detection Signals
- Code pushed to remote
- CI workflow running or recently completed
- No unpushed local changes

### Suggested Actions
- `/watch` — Live monitoring with failure diagnosis
- `/watch-status` — Quick status check
- If failed: review log-analyzer diagnosis, fix, re-ship

### Exit to Done
CI passes, deployment verified.

### Relevant Plugins
- **deploy-watch** — `/watch` and `/watch-status`

## Phase 6: Done

### What Happens
- CI passed, deployment successful
- Create pull request (if not already created)
- Get review, merge, clean up

### Detection Signals
- No unpushed changes
- CI passed (conclusion: success)
- Branch is up to date with remote

### Suggested Actions
- Create PR: `gh pr create`
- After merge, clean up: `git checkout main && git pull && git branch -d feature/xyz`

### Relevant Plugins
- None required — this is standard git workflow

## Phase Detection Logic

For the `/phase` command and lifecycle-manager agent:

```
if commits_ahead == 0 && changed_files == 0:
    phase = "plan"
elif only_story_files_changed:
    phase = "design"
elif has_unpushed_commits && all_committed:
    phase = "ship"
elif ci_running:
    phase = "monitor"
elif ci_passed && no_unpushed:
    phase = "done"
else:
    phase = "develop"  # default active phase
```

The `develop` phase is the default when none of the other specific conditions are met. This is intentional — most time is spent developing.

## Phase Transitions

```
plan ──→ design    (first story file created)
plan ──→ develop   (first source file changed, no stories)
design ──→ develop (production component work starts)
develop ──→ ship   (user runs /ship)
ship ──→ monitor   (push successful)
monitor ──→ done   (CI passes)
monitor ──→ develop (CI fails — fix and re-ship)
done ──→ (branch merged and deleted)
```

## Cross-Plugin Integration Map

```
Phase     Plugin Actions
─────     ──────────────
plan      (none)
design    design-forge: /design reference, /design story
develop   design-forge: /design component
          project-context: /context-sync (if docs stale)
ship      branch-pilot: /ship
          cicd-standards: compliance check (automatic via hook)
monitor   deploy-watch: /watch, /watch-status
done      (standard git: gh pr create, merge)
```

## References

- `/phase` command — Detect current phase
- `/branch` command — Start at plan phase
- `/ship` command — Execute the ship phase
- `branch-conventions` skill — Naming and commit standards
