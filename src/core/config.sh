#!/usr/bin/env bash
# ARB Core — paths, constants, helpers

ARB_HOME="${ARB_HOME:-$HOME/.arb}"
ARB_CONFIG="$ARB_HOME/config/arb.json"
ARB_BUS_DIR="$ARB_HOME/bus/channels"
ARB_KNOWLEDGE_DB="$ARB_HOME/knowledge/main.sqlite"
ARB_KNOWLEDGE_CLI="$ARB_HOME/knowledge/lib/oc-knowledge.sh"
ARB_REGISTRY="$ARB_HOME/registry"
ARB_RUNTIME="${ARB_RUNTIME:-claude-code}"
ARB_VERSION="0.1.0"

die() { echo "ERROR: $*" >&2; exit 1; }

arb_ensure_home() {
  mkdir -p "$ARB_HOME"/{config,bus/lib,knowledge/lib,registry/{runtimes,nodes,agents},integrations,logs}
}

arb_json_field() {
  local file="$1" field="$2"
  python3 -c "import json; print(json.load(open('$file')).get('$field',''))" 2>/dev/null
}
