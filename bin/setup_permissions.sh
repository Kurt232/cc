#!/bin/bash
set -e

# Always create .claude/ in the project root (where this script lives)
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$PROJECT_DIR/.claude"

cat > "$PROJECT_DIR/.claude/settings.json" << 'EOF'
{
  "permissions": {
    "deny": [
      "Read(../**)",
      "Edit(../**)",
      "Write(../**)",
      "Read(~/**)",
      "Edit(~/**)",
      "Write(~/**)",
      "Read(/**)",
      "Edit(/**)",
      "Write(/**)",
      "Bash(rm -rf /)",
      "Bash(rm -rf ~*)",
      "Bash(rm -rf ../*)",
      "Bash(rm -rf .)",
      "Bash(cd ~*)",
      "Bash(cd /*)",
      "Bash(cd ../*)"
    ]
  }
}
EOF

echo "✓ .claude/settings.json created in $PROJECT_DIR"
echo ""
echo "  On bare server:  cd $PROJECT_DIR && claude"
echo "  In container:    cd /workspace && claude --dangerously-skip-permissions"