#!/usr/bin/env bash
# arb status — health check

cmd_status() {
  echo "=== Agent Runtime Bus (ARB) v${ARB_VERSION} ==="
  echo ""

  [[ -f "$ARB_CONFIG" ]] && echo "  Config:     OK" || echo "  Config:     MISSING"

  if [[ -f "$ARB_KNOWLEDGE_DB" ]]; then
    local chunks
    chunks=$(sqlite3 "$ARB_KNOWLEDGE_DB" "SELECT count(*) FROM chunks" 2>/dev/null || echo "?")
    echo "  Knowledge:  $chunks chunks"
  else
    echo "  Knowledge:  NOT LINKED"
  fi

  local ch_count=0 msg_count=0
  if [[ -d "$ARB_BUS_DIR" ]]; then
    for f in "$ARB_BUS_DIR"/**/*.jsonl; do
      [[ -f "$f" ]] || continue
      ch_count=$((ch_count + 1))
      msg_count=$((msg_count + $(wc -l < "$f" | tr -d ' ')))
    done
    echo "  Bus:        $ch_count channels, $msg_count messages"
  else
    echo "  Bus:        NOT LINKED"
  fi

  local rt_count=0 nd_count=0 ag_count=0
  [[ -d "$ARB_REGISTRY/runtimes" ]] && rt_count=$(ls "$ARB_REGISTRY/runtimes/"*.json 2>/dev/null | wc -l | tr -d ' ')
  [[ -d "$ARB_REGISTRY/nodes" ]] && nd_count=$(ls "$ARB_REGISTRY/nodes/"*.json 2>/dev/null | wc -l | tr -d ' ')
  [[ -d "$ARB_REGISTRY/agents" ]] && ag_count=$(ls -d "$ARB_REGISTRY/agents/"*/ 2>/dev/null | wc -l | tr -d ' ')
  echo "  Runtimes:   $rt_count"
  echo "  Nodes:      $nd_count"
  echo "  Agents:     $ag_count"

  # Inference
  local ollama_url
  ollama_url=$(python3 -c "
import json
c = json.load(open('$ARB_CONFIG'))
print(c.get('inference',{}).get('primary',{}).get('base_url',''))
" 2>/dev/null)
  if [[ -n "$ollama_url" ]]; then
    echo ""
    echo "--- Inference ---"
    if curl -s --connect-timeout 2 "$ollama_url/" >/dev/null 2>&1; then
      echo "  Ollama:     ONLINE ($ollama_url)"
    else
      echo "  Ollama:     OFFLINE ($ollama_url)"
    fi
  fi
}
