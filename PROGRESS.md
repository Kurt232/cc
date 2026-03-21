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

## 2026-03-21
- **Task**: `start.sh` 改为默认使用 container 方案
- **做了什么**: 在 `start.sh` 和 `projects/meta/start.sh` 中将 `DOCKER` 默认值改为 `1`（`DOCKER=${DOCKER:-1}`），并将 Path B 的检查条件从 `${DOCKER:-}` 改为 `${DOCKER}`，Path C 注释更新为 `DOCKER=0` 退出 docker 的说明
- **如何避免**: 改变默认行为时要同步更新 meta 模板，保持 root 和 meta 的 start.sh 一致
