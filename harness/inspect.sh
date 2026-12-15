#!/usr/bin/env bash
# Lists the rollout PRs that flow opened for one version, with their merge state.
# Usage: harness/inspect.sh <version>
set -euo pipefail

version=${1:?version, e.g. v0.0.1}
gh pr list --repo umiyosh/flow-automerge-sandbox --state all --limit 50 \
  --json number,headRefName,state,mergedAt,autoMergeRequest,labels \
  --jq ".[] | select(.headRefName | endswith(\"-$version-1\") or endswith(\"-$version-2\") or endswith(\"-$version-3\"))
        | [.number, .headRefName, .state, (.autoMergeRequest != null), (.mergedAt // \"-\"), ([.labels[].name] | join(\",\"))] | @tsv"
