# branch-pilot

**A Claude Code plugin that manages the full branch lifecycle from creation through deployment.**

One plugin to rule the workflow. Create branches with enforced naming, track your development phase, and ship with a single command that runs typecheck, build, push, and deployment monitoring.

---

## Installation

### Step 1: Add the marketplace

```
/plugin marketplace add roger-emerson/branch-pilot
```

### Step 2: Install the plugin

```
/plugin install branch-pilot@roger-emerson-branch-pilot
```

### Step 3: Restart Claude Code

---

## Commands

### `/branch`

Create a new branch with naming convention enforcement.

```
/branch feature/user-auth     # Create feature branch
/branch fix/login-redirect    # Create fix branch
/branch chore/upgrade-deps    # Create maintenance branch
/branch hotfix/api-timeout    # Create urgent fix branch
```

**Enforced conventions:**
- Must start with `feature/`, `fix/`, `chore/`, or `hotfix/`
- Lowercase, hyphens, no spaces
- Auto-stashes uncommitted changes
- Sets up remote tracking

### `/ship`

The big button. One command to go from local changes to deployed code.

```
/ship                              # Full pipeline
/ship --skip-watch                 # Skip deployment monitoring
/ship --message "Add user auth"    # Use this commit message
```

**Pipeline:**
1. Typecheck (`npm run typecheck`) — blocks on failure
2. Build (`npm run build`) — blocks on failure
3. Commit (if uncommitted changes)
4. Push to remote
5. Start deployment monitoring (via deploy-watch `/watch`)

### `/phase`

Show your current development phase and what to do next.

```
/phase
```

**Phases:**
```
[x] plan      — Fresh branch, define scope
[x] design    — Create Storybook stories
[>] develop   — Write production code  ← you are here
[ ] ship      — Typecheck, build, push
[ ] monitor   — Watch CI/CD
[ ] done      — PR, merge, clean up
```

---

## How It Works

### Phase Detection

branch-pilot reads your git state to determine where you are:

| Signal | Detected Phase |
|--------|---------------|
| 0 commits, 0 changes | plan |
| Story files changed | design |
| Source files changed | develop |
| All committed, unpushed | ship |
| Pushed, CI running | monitor |
| CI passed | done |

### Cross-Plugin Integration

branch-pilot orchestrates the other plugins:

```
/branch feature/xyz
    ↓
[plan] ──→ [design] ──→ [develop] ──→ [ship] ──→ [monitor] ──→ [done]
            design-forge    design-forge   branch-pilot  deploy-watch
            /design ref     /design comp   /ship         /watch
            /design story                  cicd-standards
                                           (auto-check)
```

- **design-forge** — Referenced in design and develop phases
- **deploy-watch** — Invoked by `/ship` after pushing
- **cicd-standards** — Compliance checked automatically via hooks
- **project-context** — Docs freshness checked at session start

---

## Session Hook

At session start (on feature branches only), branch-pilot shows:
- Current branch name
- Workflow phase
- Commits ahead of main
- Changed files count
- Unpushed commits
- Phase-specific suggestion

Stays silent on `main`/`master` and in non-git directories.

---

## Plugin Architecture

```
branch-pilot/
├── .claude-plugin/
│   ├── plugin.json                   # Plugin manifest
│   └── marketplace.json              # Distribution config
├── commands/
│   ├── branch.md                     # /branch — create with conventions
│   ├── ship.md                       # /ship — typecheck, build, push, watch
│   └── phase.md                      # /phase — show current phase
├── agents/
│   └── lifecycle-manager.md          # Track branch state, suggest actions
├── skills/
│   ├── branch-conventions/SKILL.md   # Naming, commits, PR templates
│   └── workflow-phases/SKILL.md      # 6 phase definitions
├── hooks/
│   ├── hooks.json                    # SessionStart hook
│   └── branch-status.sh             # Phase detection at session start
└── README.md
```

---

## The Full Plugin Fleet

branch-pilot is the orchestrator that ties everything together:

```
cicd-standards          ← Foundation: CI/CD enforcement + DORA metrics
project-context         ← Documentation: CLAUDE.md lifecycle
design-forge            ← UI: reference → story → component → page
deploy-watch            ← Monitoring: watch deployments, diagnose failures
branch-pilot            ← Orchestrator: ties all plugins into one workflow
```

---

## License

MIT
