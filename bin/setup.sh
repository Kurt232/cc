#!/bin/bash
set -e

echo "=== Claude Code Pipeline Setup ==="

mkdir -p src scripts .claude

if [ ! -d .git ]; then
    git init
    echo "Git repo initialized"
fi

[ ! -f CLAUDE.md ] && cp config/CLAUDE.md.template CLAUDE.md
[ ! -f tasks.md ] && cp config/tasks.md.template tasks.md
[ ! -f PROGRESS.md ] && echo "# Progress Log" > PROGRESS.md

echo "Setup complete. Next: run scripts/setup_permissions.sh"
