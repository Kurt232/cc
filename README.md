# Claude Code Pipeline

An agentic coding pipeline that is self-hosting: this repo uses the same structure it provides to its sub-projects. Every project (including this one) has the same shape: `start.sh` + `CLAUDE.md` + `tasks.md` + `PROGRESS.md`. The skeleton lives in `projects/meta/` — new projects are cloned from it, and updates propagate via `git rebase`.

## Repo Structure
```
cc/                        ← this project (the pipeline itself)
├── start.sh               ← CC entry point (same role as in sub-projects)
├── Dockerfile             ← Docker build for cc itself
├── CLAUDE.md              ← shared rules (from meta, rebase-safe)
├── README.md              ← project-specific docs (this file)
├── tasks.md
├── PROGRESS.md
├── bin/                   ← global infra tools
│   ├── new_project.sh     ← clone meta to create a new project
│   ├── sync.sh            ← sync meta updates to all projects
│   └── setup.sh
└── projects/
    ├── meta/              ← skeleton template (all projects descend from this)
    │   ├── start.sh
    │   ├── Dockerfile
    │   ├── CLAUDE.md
    │   └── setup.sh
    └── <name>/            ← cloned from meta, own git history
        └── (same shape)
```

## Tech Stack
- Shell scripts (bash) for orchestration
- Git worktrees for worker isolation
- tmux for session management
- Docker for per-project containerization (`DOCKER=1 ./start.sh`)

## Architecture

### start.sh
Every project (root included) has `start.sh` as its CC entry point. Three paths:
- Default: `./start.sh` (interactive) or `NUM_WORKERS=3 ./start.sh` (parallel via worktrees + tmux)
- Docker: `DOCKER=1 ./start.sh` — builds image, runs container with volume-mounted project
- In-container: `CC_IN_CONTAINER=1` (set by Dockerfile) — runs `claude --dangerously-skip-permissions`
- `DOCKER=1 NUM_WORKERS=3 ./start.sh` — host creates worktrees, each worker runs in its own container
- API key via `-e ANTHROPIC_API_KEY` or `--env-file .env`

### Meta Repo
- `bin/new_project.sh <name>` clones `projects/meta/` → `projects/<name>/` with `meta` remote
- **Skeleton 更新流程**：先改 `projects/meta/` → 各项目 `git fetch meta && git rebase meta/main`
- cc 的历史已 rebase 到 meta 上 — `meta/main` 是 cc 历史的 root ancestor

### Worktree Shared Files
Workers in parallel mode use symlinks to share state:
- `tasks.md` (task queue, with file lock)
- `api-key.json` (API keys)

**PROGRESS.md must NOT be symlinked.** Each worktree writes directly to the main repo's PROGRESS.md via absolute path or `git -C`.

## Known Issues & Lessons
<!-- Append from PROGRESS.md reviews -->
