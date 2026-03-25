#!/bin/bash
# Add cc-meta skeleton to an existing project in projects/
# Works with both git repos and plain directories.
set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT_NAME="$1"

if [ -z "$PROJECT_NAME" ]; then
    echo "Usage: bin/add_project.sh <project-name>"
    exit 1
fi

PROJECT_DIR="$REPO_ROOT/projects/$PROJECT_NAME"
META_DIR="$REPO_ROOT/projects/meta"

if [ ! -d "$PROJECT_DIR" ]; then
    echo "Error: $PROJECT_DIR does not exist"
    exit 1
fi

if [ ! -d "$META_DIR/.git" ]; then
    echo "Error: meta repo not found at $META_DIR"
    exit 1
fi

cd "$PROJECT_DIR"

# Initialize git if not already a repo
if [ ! -d .git ]; then
    echo "Not a git repo — initializing..."
    git init
    git add -A
    git commit -m "init: import existing files"
fi

# Add meta as remote if not already present
if git remote get-url meta &>/dev/null; then
    echo "Remote 'meta' already exists, fetching..."
else
    git remote add meta "$META_DIR"
fi

git fetch meta

# Merge meta skeleton, allowing unrelated histories
git merge meta/main --allow-unrelated-histories --no-edit

echo ""
echo "Merged cc-meta into: $PROJECT_DIR"
echo "  To pull skeleton updates: git fetch meta && git merge meta/main"
