#!/usr/bin/env bash
# ARB Installer — sets up ~/.arb app data + links CLI
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")"; pwd)"
ARB_HOME="${ARB_HOME:-$HOME/.arb}"

echo "=== Installing Agent Runtime Bus (ARB) ==="
echo "  Project: $PROJECT_DIR"
echo "  App data: $ARB_HOME"
echo ""

# ── 1. App data directories ──
echo "[1/5] Creating app data directories..."
mkdir -p "$ARB_HOME"/{config,bus/lib,knowledge/lib,registry/{runtimes,nodes,agents},integrations/{claude-code,openclaw,opencode,cursor},logs}

# ── 2. Default config (skip if exists) ──
echo "[2/5] Config..."
if [[ ! -f "$ARB_HOME/config/arb.json" ]]; then
  cp "$PROJECT_DIR/src/core/default-config.json" "$ARB_HOME/config/arb.json" 2>/dev/null || \
  cat > "$ARB_HOME/config/arb.json" <<'CONF'
{
  "version": "0.1.0",
  "name": "Agent Runtime Bus",
  "short": "ARB",
  "bus": { "backend": "clawbus", "channels_dir": "~/.arb/bus/channels", "default_ttl": 86400 },
  "knowledge": { "backend": "sqlite-fts5", "db": "~/.arb/knowledge/main.sqlite" },
  "inference": { "primary": { "provider": "ollama", "base_url": "http://localhost:11434", "model": "" } },
  "runtimes": {}
}
CONF
  echo "  Created default config"
else
  echo "  Config exists, skipping"
fi

# ── 3. Link CLI ──
echo "[3/5] Linking CLI..."
chmod +x "$PROJECT_DIR/src/arb.sh"
ln -sfn "$PROJECT_DIR/src/arb.sh" "$ARB_HOME/bin/arb"
mkdir -p "$ARB_HOME/bin"
ln -sfn "$PROJECT_DIR/src/arb.sh" "$ARB_HOME/bin/arb"
echo "  $ARB_HOME/bin/arb → $PROJECT_DIR/src/arb.sh"

# ── 4. Install runtime plugins (if requested) ──
echo "[4/5] Plugins..."
for plugin_dir in "$PROJECT_DIR"/plugins/*/; do
  [[ -d "$plugin_dir" ]] || continue
  local_install="$plugin_dir/install.sh"
  if [[ -x "$local_install" ]]; then
    echo "  Installing plugin: $(basename "$plugin_dir")"
    bash "$local_install" "$ARB_HOME"
  else
    echo "  Skipping $(basename "$plugin_dir") (no install.sh)"
  fi
done

# ── 5. PATH hint ──
echo "[5/5] PATH setup..."
if echo "$PATH" | grep -q "$ARB_HOME/bin"; then
  echo "  Already in PATH"
else
  echo "  Add to your shell rc:"
  echo "    export PATH=\"$ARB_HOME/bin:\$PATH\""
fi

echo ""
echo "=== ARB installed ==="
echo "  Run: arb status"
echo "  Or:  $ARB_HOME/bin/arb status"
