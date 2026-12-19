#!/bin/zsh
# Fetch PR metadata and comment threads for "id<TAB>repo" lines on stdin.
# Writes <outdir>/<id>.pr.json and <outdir>/<id>.threads.json.
# Usage: fetch_pr_data.sh <outdir> [org-url] [project] < prs.tsv
set -u
OUT=${1:?usage: fetch_pr_data.sh <outdir> [org-url] [project] < prs.tsv}
ORG=${2:-https://dev.azure.com/M3LLC}
PROJ=${3:-Data and Analytics}
mkdir -p "$OUT"
while IFS=$'\t' read -r id repo _; do
  [[ -z "$id" ]] && continue
  az repos pr show --org "$ORG" --id "$id" -o json > "$OUT/$id.pr.json" || print -u2 "WARN: pr show failed for $id"
  az devops invoke --org "$ORG" --area git --resource pullRequestThreads \
    --route-parameters project="$PROJ" repositoryId="$repo" pullRequestId="$id" \
    --api-version 7.1 -o json > "$OUT/$id.threads.json" || print -u2 "WARN: threads failed for $id"
  print "$id $repo threads=$(jq '.value|length' "$OUT/$id.threads.json" 2>/dev/null)"
done
