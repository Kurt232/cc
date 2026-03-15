#!/bin/bash
# Clone all projects listed in projects.list
set -e

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LIST="$REPO_ROOT/projects.list"

if [ ! -f "$LIST" ]; then
    echo "Error: projects.list not found"
    exit 1
fi

mkdir -p "$REPO_ROOT/projects"

while IFS= read -r line; do
    # Skip comments and empty lines
    [[ "$line" =~ ^#.*$ || -z "$line" ]] && continue

    NAME=$(echo "$line" | awk '{print $1}')
    URL=$(echo "$line" | awk '{print $2}')

    if [ -d "$REPO_ROOT/projects/$NAME" ]; then
        echo "Skip: $NAME (already exists)"
    else
        echo "Cloning: $NAME ← $URL"
        git clone "$URL" "$REPO_ROOT/projects/$NAME"
    fi
done < "$LIST"

echo "Done."
