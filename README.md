# Claude Code Pipeline

A self-hosting agentic coding pipeline inspired by [胡渊鸣's workflow](https://zhuanlan.zhihu.com/p/2007147036185744607). Every project — including this pipeline itself — has the same shape: `start.sh` + `CLAUDE.md` + `tasks.md` + `PROGRESS.md`. New projects are copies of this pattern.

No Docker, no sudo required. Runs on a shared lab server with normal user access.

## Core Ideas

- **Self-hosting**: The pipeline uses the same structure it provides to sub-projects. This repo is project #0.
- **Ralph loop**: `start.sh` can launch N Claude Code workers that continuously pick tasks, complete them, commit, and loop
- **Git worktree parallelism**: Each worker gets an isolated worktree + branch, so N workers run simultaneously without conflicts
- **CLAUDE.md + PROGRESS.md**: Standing instructions + accumulated lessons. Gives Claude "memory" across sessions
- **Portable**: No hardcoded paths. `start.sh` is always the entry point — works locally, over SSH, or as a Docker entrypoint (planned)

## Architecture

```
cc/                                ← this repo IS a project (project #0)
├── start.sh                       ← CC entry point (same as sub-projects)
├── CLAUDE.md                      ← instructions for developing the pipeline
├── tasks.md                       ← pipeline development tasks
├── PROGRESS.md                    ← pipeline development log
├── .claude/settings.json          ← permission sandbox
│
├── bin/                           ← global infra tools
│   ├── new_project.sh             ← create project from templates
│   ├── setup.sh                   ← initial repo setup
│   └── setup_permissions.sh       ← write .claude/settings.json
│
├── config/                        ← templates (extracted from root's own files)
│   ├── CLAUDE.md.template
│   ├── tasks.md.template
│   └── start.sh.template
│
└── projects/                      ← sub-projects (each is its own git repo)
    └── <name>/                    ← independent repo, same shape as root
        ├── start.sh
        ├── CLAUDE.md
        ├── tasks.md
        └── PROGRESS.md
```

## Quick Start

```bash
# 1. Install Claude Code (no sudo)
npm install -g @anthropic-ai/claude-code --prefix ~/.local
export PATH="$HOME/.local/bin:$PATH"  # also add to ~/.bashrc

# 2. Clone and set up
git clone git@github.com:YOUR_USERNAME/claude-pipeline.git cc
cd cc
bash bin/setup.sh
bash bin/setup_permissions.sh

# 3. Authenticate (one-time)
claude  # follow auth flow, then exit

# 4. Work on the pipeline itself
./start.sh                          # interactive
NUM_WORKERS=3 ./start.sh            # parallel Ralph loop

# 5. Create a new sub-project
bash bin/new_project.sh my-app
cd projects/my-app
vim CLAUDE.md                       # describe your project
vim tasks.md                        # add tasks
./start.sh                          # launch CC
```

## Permission Sandbox

On a shared server (no `--dangerously-skip-permissions`), `.claude/settings.json` denies all access outside the project directory:

```json
{
  "permissions": {
    "deny": [
      "Read(../**)", "Edit(../**)", "Write(../**)",
      "Read(~/**)",  "Edit(~/**)",  "Write(~/**)",
      "Read(/**)",   "Edit(/**)",   "Write(/**)",
      "Bash(rm -rf /)", "Bash(rm -rf ~*)", "Bash(rm -rf ../*)", "Bash(rm -rf .)",
      "Bash(cd ~*)", "Bash(cd /*)", "Bash(cd ../*)"
    ]
  }
}
```

Run `bin/setup_permissions.sh` to create this. Verify: `claude` → `/permissions`.

## How start.sh Works

Every project's `start.sh` supports two modes:

```bash
# Interactive: single CC session
./start.sh

# One-shot task
./start.sh "Add pagination to /api/papers"

# Parallel Ralph loop: N workers in tmux + worktrees
NUM_WORKERS=3 ./start.sh
```

In parallel mode, each worker runs:
```
while true:
    claude -p "Read CLAUDE.md. Pick one unchecked task from tasks.md,
               complete it, update PROGRESS.md, commit, and exit."
    sleep 15
```

Monitor with `tmux ls` / `tmux attach -t cc-<project>-1`.

## Creating Projects

```bash
bash bin/new_project.sh my-app
```

This creates `projects/my-app/` as an **independent git repo** with:
- `CLAUDE.md` — edit to describe your project
- `tasks.md` — edit to add your tasks
- `start.sh` — entry point, ready to use
- `PROGRESS.md` — empty, Claude fills this in

Each project has its own git history, branches, and worktrees — completely isolated from the pipeline repo and from each other. Optionally add a remote: `git remote add origin git@github.com:YOU/my-app.git`.

## CLAUDE.md and PROGRESS.md

**CLAUDE.md** — standing instructions: what the project is, workflow rules, architecture notes.

**PROGRESS.md** — Claude's working memory. After each task, Claude appends what it did and lessons learned. Future sessions read this and avoid repeating mistakes.

*"把你的经验教训沉淀到 PROGRESS.md 里面，同样的错误下次不要再犯"* — 胡渊鸣

## Installing Node.js Without Sudo

```bash
# nvm (recommended)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
source ~/.bashrc
nvm install 22

# Or direct binary
curl -L https://nodejs.org/dist/v22.12.0/node-v22.12.0-linux-x64.tar.xz | tar xJ
echo 'export PATH="$HOME/node-v22.12.0-linux-x64/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc

# Then:
npm install -g @anthropic-ai/claude-code
```

## Safety Checklist

- [ ] `bin/setup_permissions.sh` has been run
- [ ] `claude` → `/permissions` shows deny rules active
- [ ] Test: ask Claude to `cat ~/.bashrc` — should be BLOCKED
- [ ] Test: ask Claude to create a file in the project — should WORK
- [ ] `tmux` is available

---

License: Personal use.
