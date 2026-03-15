#!/bin/bash
# Create a new project from templates (as its own git repo)
set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT_NAME="$1"

if [ -z "$PROJECT_NAME" ]; then
    echo "Usage: bin/new_project.sh <project-name>"
    exit 1
fi

PROJECT_DIR="$REPO_ROOT/projects/$PROJECT_NAME"

if [ -d "$PROJECT_DIR" ]; then
    echo "Error: $PROJECT_DIR already exists"
    exit 1
fi

mkdir -p "$PROJECT_DIR/.claude"
cp "$REPO_ROOT/config/CLAUDE.md.template" "$PROJECT_DIR/CLAUDE.md"
cp "$REPO_ROOT/config/tasks.md.template" "$PROJECT_DIR/tasks.md"
cp "$REPO_ROOT/config/start.sh.template" "$PROJECT_DIR/start.sh"
cp "$REPO_ROOT/.claude/settings.json" "$PROJECT_DIR/.claude/settings.json"
chmod +x "$PROJECT_DIR/start.sh"
echo "# Progress Log" > "$PROJECT_DIR/PROGRESS.md"

# Initialize as independent git repo
cd "$PROJECT_DIR"
git init
git add -A
git commit -m "init: bootstrap from pipeline template"

echo ""
echo "Created project: $PROJECT_DIR (independent git repo)"
echo "  1. Edit CLAUDE.md — describe your project"
echo "  2. Edit tasks.md  — add your tasks"
echo "  3. ./start.sh     — launch Claude Code"
echo ""
echo "Optional: git remote add origin git@github.com:YOU/$PROJECT_NAME.git"
