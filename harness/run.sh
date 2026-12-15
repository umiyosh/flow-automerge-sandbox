#!/usr/bin/env bash
# Runs flow locally against this repository for one image event.
# Usage: FLOW_DIR=<checkout of flow> harness/run.sh <reserve|immediate> <version>
# Each run needs a new version (e.g. v0.0.1), because flow names its branches after it.
set -euo pipefail

mode=${1:?mode: reserve or immediate}
version=${2:?version, e.g. v0.0.1}
flow_dir=${FLOW_DIR:?set FLOW_DIR to a checkout of ubie-oss/flow}
here=$(cd "$(dirname "$0")" && pwd)
bin="$here/.bin/flow"

mkdir -p "$here/.bin"
(cd "$flow_dir" && go build -o "$bin" .)

export FLOW_CONFIG_PATH="$here/config.yaml"
FLOW_GITHUB_TOKEN=$(gh auth token)
export FLOW_GITHUB_TOKEN
export FLOW_ENABLE_AUTO_MERGE=true
export FLOW_AUTO_MERGE_MODE="$mode"
export PORT=18080

"$bin" &
pid=$!
trap 'kill "$pid"' EXIT
sleep 2

# The same shape as a Pub/Sub push of a Container Registry event.
data=$(printf '{"action":"INSERT","tag":"registry.example.com/flow-test/app:%s"}' "$version" | base64)
curl -sS -X POST "http://localhost:$PORT/" \
  -H 'Content-Type: application/json' \
  -d "{\"message\":{\"data\":\"$data\",\"id\":\"1\"}}"
echo
