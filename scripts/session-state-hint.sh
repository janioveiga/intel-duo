#!/usr/bin/env bash
set -euo pipefail

# Read stdin payload from Antigravity SessionStart hook
INPUT="$(cat || true)"

# Extract cwd from camelCase JSON payload (fallback to current dir)
CWD="$(python3 -c '
import json, sys
try:
    data = json.loads(sys.stdin.read() or "{}")
    print(data.get("cwd") or "")
except Exception:
    print("")
' <<< "$INPUT")"

if [ -z "$CWD" ] || [ ! -d "$CWD" ]; then
  echo '{}'
  exit 0
fi

# Find active research/*/STATE.md files (max 5 to keep context tiny)
STATES="$(find "$CWD/research" -maxdepth 2 -type f -name "STATE.md" 2>/dev/null | sort | head -n 5 || true)"

if [ -z "$STATES" ]; then
  echo '{}'
  exit 0
fi

LIST="$(echo "$STATES" | sed "s|^$CWD/||" | paste -sd ', ' -)"

python3 -c '
import json, sys
items = sys.argv[1]
msg = (
    f"[Intel Duo] Dossiês ativos detectados: {items}. "
    "Se o usuário retomar algum desses temas, leia o STATE.md correspondente antes de pesquisar novamente."
)
print(json.dumps({
    "injectSteps": [
        {
            "systemMessage": {
                "systemMessage": msg
            }
        }
    ]
}, ensure_ascii=False))
' "$LIST"
