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
  - Root now has identical shape to sub-projects: start.sh + CLAUDE.md + TASKS.md + PROGRESS.md
- Removed `{scripts,config,.claude,src}` artifact directory (literal braces from failed mkdir)
- Lesson: the key architectural insight is self-hosting — the pipeline IS a project, templates are extracted from itself

## 2026-03-21 (4)

- **Task**: 调研通过邮件、Lark、微信接收任务并反馈结果的可行性
- **做了什么**: 对三个通道（飞书、微信生态的4条路线、邮件）做了全面调研，输出 `docs/research-messaging-integration.md`
- **关键结论**:
  - **飞书最优**: WebSocket 长连接无需公网服务器，5 分钟出 demo，完全免费，合规无风险
  - **邮件次优**: IMAP IDLE 准实时，零成本，但用户体验不如 IM
  - **企业微信可选**: 免费合规，但需公网服务器，用户需装企业微信 App
  - **个人微信 Hook 不可用**: 封号率 >80%，腾讯 2025 年封号力度加大 37%
  - **微信公众号不推荐**: 48h 客服消息窗口期是致命限制
- **Commit ID**: (pending)
- **如何避免**: 技术选型调研应优先关注合规性和可持续性，而非功能丰富度；个人微信 Hook 方案永远不要用于生产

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
