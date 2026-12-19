#!/bin/zsh
# One row per inline bot finding: pr  severity  thread-status  human-replies; then totals.
# The bot is matched by its identity id, not its display name, which other identities could copy.
# Usage: finding_stats.sh <outdir>   (BOT_ID env overrides the reviewer's identity id)
set -u
D=${1:?usage: finding_stats.sh <outdir>}
BOT=${BOT_ID:-9e7cc99c-9e73-4a72-947a-e49f0aa77618}  # Data and Analytics Build Service (M3LLC)
for f in "$D"/*.threads.json; do
  id=$(basename "$f" .threads.json)
  jq -r --arg id "$id" --arg bot "$BOT" '.value[]
    | select(.comments[0].author.id==$bot and ((.comments[0].content // "")|test("^\\*\\*(Critical|High|Medium|Low)")))
    | [$id, (.comments[0].content|capture("^\\*\\*(?<s>Critical|High|Medium|Low)").s), (.status // "n/a"),
       (.comments|map(select(.author.id!=$bot and .commentType=="text"))|length)] | @tsv' "$f"
done | awk -F'\t' '{print; sev[$2]++; st[$3]++; n++}
  END {print "TOTAL", n+0; for (k in sev) print "severity", k, sev[k]; for (k in st) print "status", k, st[k]}'
