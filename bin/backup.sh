#!/bin/bash
INTERVAL=${BACKUP_INTERVAL_MINUTES:-30}
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "[Backup] Every ${INTERVAL} min"
while true; do
    cd "$PROJECT_DIR"
    TS=$(date '+%Y-%m-%d_%H-%M-%S')
    git add -A
    git diff --cached --quiet || git commit -m "backup: $TS"
    git push origin main 2>/dev/null && echo "[Backup] $TS ok" || echo "[Backup] $TS push failed"
    sleep $((INTERVAL * 60))
done
