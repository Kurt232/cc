# Claude Code Pipeline

An agentic coding pipeline that is self-hosting: this repo uses the same structure it provides to its sub-projects. Every project (including this one) has the same shape: `start.sh` + `CLAUDE.md` + `TASKS.md` + `PROGRESS.md`. The skeleton lives in `projects/meta/` — new projects are cloned from it, and updates propagate via `git rebase`.

## Repo Structure
```
cc/                        ← this project (the pipeline itself)
├── start.sh               ← CC entry point (same role as in sub-projects)
├── Dockerfile             ← Docker build for cc itself
├── CLAUDE.md              ← shared rules (from meta, rebase-safe)
├── README.md              ← project-specific docs (this file)
├── TASKS.md
├── PROGRESS.md
├── bin/                   ← global infra tools
│   ├── new_project.sh     ← clone meta to create a new project
│   └── add_project.sh     ← merge meta into an existing project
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

```bash
./start.sh                              # 交互模式
./start.sh "do something"               # 单次任务
MODEL=sonnet EFFORT=low ./start.sh "…"  # 指定 model 和 effort
MODEL=opus EFFORT=high ./start.sh "…"
```

**Model 选项**（`MODEL=`）：

| 值 | 模型 | 适用场景 |
|---|---|---|
| `opus` | Claude Opus 4.6 | 复杂任务、架构设计 |
| `sonnet` | Claude Sonnet 4.6 | 日常开发（默认） |
| `haiku` | Claude Haiku 4.5 | 简单任务、快速迭代 |

**Effort 选项**（`EFFORT=`）：

| 值 | 说明 |
|---|---|
| `low` | 快速响应，少思考 |
| `medium` | 平衡速度和质量 |
| `high` | 深度思考，适合复杂问题 |
| `max` | 最大深度思考 |

**Timeout 选项**（`TIMEOUT=`，仅单次任务生效）：

| 值 | 说明 |
|---|---|
| `300` | 默认 5 分钟超时 |
| `600` | 10 分钟 |
| 自定义秒数 | 任意正整数 |

交互模式不受超时限制。

每次 `./start.sh` 自动创建独立的 git worktree 和 branch，多开即多 worker，互不干扰：
```bash
# 终端 1
./start.sh "implement feature A"
# 终端 2（同时）
./start.sh "fix bug B"
# 终端 3（同时）
MODEL=opus ./start.sh "design new architecture"
```

完成后在 worker branch 上合并回 main：
```bash
git rebase main && git checkout main && git merge --ff-only <worker-branch>
```

默认走 Docker 容器（`compose.yml`）。首次使用需交互登录：`./start.sh`

### Meta Repo

**创建新项目（必须用脚本，禁止手动 mkdir）**：
```bash
bin/new_project.sh <name>
# → 从 meta clone 到 projects/<name>/，自动携带 start.sh Dockerfile compose.yml 等骨架
```

**导入已有项目**：
```bash
# 把已有目录（有无 git 均可）merge 进 cc-meta 骨架
bin/add_project.sh <name>
# → 无 git 时自动 git init + commit，然后 merge meta/main
```

**Skeleton 更新流程**：先改 `projects/meta/` → 各项目 `git fetch meta && git merge meta/main`

cc 的历史已 rebase 到 meta 上 — `meta/main` 是 cc 历史的 root ancestor

### Worktree Shared Files
Workers in parallel mode use symlinks to share state:
- `TASKS.md` (task queue, with file lock)
- `api-key.json` (API keys)

**PROGRESS.md must NOT be symlinked.** Each worktree writes directly to the main repo's PROGRESS.md via absolute path or `git -C`.

## Known Issues & Lessons
<!-- Append from PROGRESS.md reviews -->
