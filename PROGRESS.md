# Progress Log

## 2026-03-15
- Initialized repo structure: scripts/, config/, .claude/settings.json
- Wrote README.md based on 胡渊鸣's article
- Refined README: fixed worktree branch bug, aligned permission docs with actual settings.json
- **Major restructure**: self-hosting pattern
  - Moved infra scripts from `scripts/` → `bin/` (setup, permissions, backup, etc.)
  - Created `start.sh` at root as the CC entry point — same role as in sub-projects
  - Created `config/start.sh.template` so new projects get the same entry point
  - Created `bin/new_project.sh` to bootstrap projects from templates
  - Root now has identical shape to sub-projects: start.sh + CLAUDE.md + tasks.md + PROGRESS.md
- Removed `{scripts,config,.claude,src}` artifact directory (literal braces from failed mkdir)
- Lesson: the key architectural insight is self-hosting — the pipeline IS a project, templates are extracted from itself

## 2026-03-21 (4)

- **Task**: 更新设置每次任务执行完 git 记录时，需要先和 remote 同步，rebase 后，解决冲突再提交
- **做了什么**: 在 root `CLAUDE.md` 和 `projects/meta/CLAUDE.md` 的 workflow 中新增 step 7：`git fetch origin && git rebase origin/main`，冲突解决后 `git push origin HEAD`；无 remote 或 push 失败时跳过
- **Commit ID**: 4a79c9d (root), f57e66f (meta)
- **遇到的问题**: `projects/meta/` 是独立 git repo，被 root `.gitignore` 的 `projects/*/` 规则忽略，`git add -f` 无法跨 repo 添加文件
- **如何解决**: 分别在 root repo 和 meta repo 各自提交
- **如何避免**: 记住 `projects/meta/` 是独立 git repo，改动需要在两个 repo 分别 commit

## 2026-03-21 (3)

- **Task**: 单次任务在 container 中设置超时（默认 5 分钟）
- **做了什么**: 在 root `start.sh` 和 `projects/meta/start.sh` 的 Path A（容器内）中：
  - 用 `timeout $TIMEOUT` 包裹 `claude -p` 调用，默认 300 秒
  - `compose.yml` 和 `docker run` 都传递 `TIMEOUT` 环境变量
  - 交互模式不受影响
  - 同时将 root `start.sh` 简化为使用 `compose.yml`（`docker compose run`）
- **Commit ID**: d8fe5a8
- **如何避免**: 改 start.sh 时两处（root + meta）必须同步超时逻辑；环境变量需要在 compose.yml 和 docker run 两处都传递

## 2026-03-21 (2)

- **Task**: container 中使用 uv 来管理 Python 环境
- **做了什么**: 在 root `Dockerfile` 和 `projects/meta/Dockerfile` 中：
  - 用 `COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/` 直接从官方镜像复制 uv 二进制，无需 pip
  - apt 中新增 `python3 python3-venv`（uv 创建 venv 所需）
- **Commit ID**: bb0ce04
- **如何避免**: 改 Dockerfile 时两处（root + meta）必须同步，否则新项目和 root 行为不一致

## 2026-03-21
- **Task**: `start.sh` 改为默认使用 container 方案
- **做了什么**: 在 `start.sh` 和 `projects/meta/start.sh` 中将 `DOCKER` 默认值改为 `1`（`DOCKER=${DOCKER:-1}`），并将 Path B 的检查条件从 `${DOCKER:-}` 改为 `${DOCKER}`，Path C 注释更新为 `DOCKER=0` 退出 docker 的说明
- **如何避免**: 改变默认行为时要同步更新 meta 模板，保持 root 和 meta 的 start.sh 一致
