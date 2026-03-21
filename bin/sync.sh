#!/bin/bash
# Sync skeleton updates from meta repo to all projects via git merge
set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
META_DIR="$REPO_ROOT/projects/meta"

if [ ! -d "$META_DIR/.git" ]; then
    echo "Error: meta repo not found at $META_DIR"
    exit 1
fi

# Pull latest meta (in case it has a remote)
(cd "$META_DIR" && git pull 2>/dev/null || true)

for PROJECT_DIR in "$REPO_ROOT"/projects/*/; do
    [ ! -d "$PROJECT_DIR/.git" ] && continue
    PROJECT_NAME="$(basename "$PROJECT_DIR")"
    [ "$PROJECT_NAME" = "meta" ] && continue

    echo "=== Syncing $PROJECT_NAME ==="
    cd "$PROJECT_DIR"

    # Ensure meta remote exists
    git remote get-url meta &>/dev/null || git remote add meta "$META_DIR"
    git fetch meta

    if git merge meta/main --no-edit; then
        echo "  Merged OK"
    else
        echo "  CONFLICT — resolve manually in $PROJECT_DIR"
    fi
    echo ""
done

echo "=== Sync complete ==="
