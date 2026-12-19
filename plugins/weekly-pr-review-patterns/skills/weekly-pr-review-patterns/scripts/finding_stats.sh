#!/bin/zsh
# One row per inline bot finding: pr  severity  thread-status  human-replies; then totals.
# Usage: finding_stats.sh <outdir>   (BOT_NAME env overrides the reviewer's display name)
set -u
D=${1:?usage: finding_stats.sh <outdir>}
BOT=${BOT_NAME:-Data and Analytics Build Service (M3LLC)}
for f in "$D"/*.threads.json; do
  id=$(basename "$f" .threads.json)
  jq -r --arg id "$id" --arg bot "$BOT" '.value[]
    | select(.comments[0].author.displayName==$bot and ((.comments[0].content // "")|test("^\\*\\*(Critical|High|Medium|Low)")))
    | [$id, (.comments[0].content|capture("^\\*\\*(?<s>Critical|High|Medium|Low)").s), (.status // "n/a"),
       (.comments|map(select(.author.displayName!=$bot and .commentType=="text"))|length)] | @tsv' "$f"
done | awk -F'\t' '{print; sev[$2]++; st[$3]++; n++}
  END {print "TOTAL", n+0; for (k in sev) print "severity", k, sev[k]; for (k in st) print "status", k, st[k]}'
