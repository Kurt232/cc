# Task Queue

## Pending
- [ ] 删除 .claude/settings.json 权限方案，改用 container 隔离（Dockerfile + --dangerously-skip-permissions）
- [ ] 调整初始化设置（new_project.sh、setup.sh 等适配 container 方案）
- [ ] Write `bin/status.sh` to show all running workers and their project/branch status
- [ ] Test full flow: `bin/new_project.sh` → edit tasks → `./start.sh` → verify CC completes a task

## In Progress

## Done
- [x] Initialize repo structure
- [x] Write README.md
- [x] Restructure: `scripts/` → `bin/` (infra) + `start.sh` (per-project entry point)
- [x] Create `bin/new_project.sh` to bootstrap projects from config/ templates
- [x] Create `config/start.sh.template`
- [x] Self-hosting: root has same shape as sub-projects (start.sh + CLAUDE.md + tasks.md + PROGRESS.md)
