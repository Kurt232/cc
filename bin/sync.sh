#!/bin/bash
# Sync shared files from pipeline to all existing projects.
# - settings.json, start.sh: direct overwrite (fully generic)
# - CLAUDE.md: copy template in, let CC do intelligent merge
set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

for PROJECT_DIR in "$REPO_ROOT"/projects/*/; do
    [ ! -d "$PROJECT_DIR/.git" ] && continue
    PROJECT_NAME="$(basename "$PROJECT_DIR")"
    echo "=== Syncing $PROJECT_NAME ==="

    # Direct overwrite: fully generic files
    mkdir -p "$PROJECT_DIR/.claude"
    cp "$REPO_ROOT/.claude/settings.json" "$PROJECT_DIR/.claude/settings.json"
    cp "$REPO_ROOT/config/start.sh.template" "$PROJECT_DIR/start.sh"
    chmod +x "$PROJECT_DIR/start.sh"
    echo "  Copied settings.json, start.sh"

    # CLAUDE.md: copy template in, let CC merge
    cp "$REPO_ROOT/config/CLAUDE.md.template" "$PROJECT_DIR/.sync_template"
    echo "  Copied CLAUDE.md template → .sync_template"

    (
        cd "$PROJECT_DIR"
        claude -p "Read .sync_template (the latest shared template) and your current CLAUDE.md. \
Update the shared sections in CLAUDE.md (Workflow, Commit Format, Rules) to match the template, \
while keeping all project-specific sections (project description, Tech Stack, Architecture, Known Issues) unchanged. \
Then delete .sync_template. Commit with message 'sync: update shared sections from pipeline template'."
    )

    echo "  Done: $PROJECT_NAME"
    echo ""
done

echo "=== Sync complete ==="
