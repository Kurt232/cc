# Task Queue

## Pending
- [ ] 实现胡渊鸣任务生命周期：dev-tasks.json 原子领取、per-task worktree+branch、自动 rebase merge 到 main、symlink 共享、清理
- [ ] 在 CLAUDE.md 中添加冲突处理规程：rebase 失败处理流程、测试失败处理流程、**不要放弃**原则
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
