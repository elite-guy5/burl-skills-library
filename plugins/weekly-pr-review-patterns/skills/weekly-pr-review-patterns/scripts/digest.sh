#!/bin/zsh
# Compact per-PR digest: metadata plus text comment threads (system/vote threads dropped).
# Bot summaries are kept to 900 chars, other comments to 450.
# Usage: digest.sh <outdir>   (BOT_NAME env overrides the reviewer's display name)
set -u
D=${1:?usage: digest.sh <outdir>}
BOT=${BOT_NAME:-Data and Analytics Build Service (M3LLC)}
for f in "$D"/*.pr.json; do
  id=$(basename "$f" .pr.json)
  jq -r '"=== #\(.pullRequestId) [\(.repository.name)] \(.status) -> \(.targetRefName|sub("refs/heads/";"")) | by \(.createdBy.displayName) | created \(.creationDate[0:16]) closed \(.closedDate[0:16])\nTITLE: \(.title)\nDESC: \((.description // "(none)")|gsub("\\s+";" ")|.[0:500])\nREVIEWERS: \([.reviewers[]|"\(.displayName|.[0:30])=\(.vote)\(if .isRequired then "(req)" else "" end)"]|join(", "))"' "$f"
  jq -r --arg bot "$BOT" '.value[]
    | select(any(.comments[]; .commentType=="text"))
    | "  -- thread \(.id) status=\(.status // "n/a") file=\(.threadContext.filePath // "-")",
      (.comments[] | select(.commentType=="text")
        | "     [\(if .author.displayName==$bot then "BOT" else (.author.displayName|.[0:20]) end)] \((.content // "")|gsub("\\s+";" ")|.[0:(if test("Automated Code Review") then 900 else 450 end)])")' "$D/$id.threads.json"
done
