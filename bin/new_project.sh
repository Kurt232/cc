#!/bin/bash
# Create a new project by cloning the meta repo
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

META_DIR="$REPO_ROOT/projects/meta"

if [ ! -d "$META_DIR/.git" ]; then
    echo "Error: meta repo not found at $META_DIR"
    exit 1
fi

git clone "$META_DIR" "$PROJECT_DIR"
cd "$PROJECT_DIR"
git remote rename origin meta

echo ""
echo "Created project: $PROJECT_DIR (cloned from meta)"
echo "  To pull skeleton updates: git fetch meta && git merge meta/main"
echo "  To add GitHub remote:     git remote add origin git@github.com:YOU/$PROJECT_NAME.git"
