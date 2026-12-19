#!/bin/zsh
# List PRs closed (completed + abandoned) since a date, project-wide, as TSV:
# id  status  closedDate  creationDate  repo  target  author  title
# Usage: list_closed_prs.sh <since YYYY-MM-DD> [org-url] [project]
set -u
SINCE=${1:?usage: list_closed_prs.sh <since YYYY-MM-DD> [org-url] [project]}
ORG=${2:-https://dev.azure.com/M3LLC}
PROJ=${3:-Data and Analytics}
TOP=400
for s in completed abandoned; do
  all=$(az repos pr list --org "$ORG" --project "$PROJ" --status $s --top $TOP -o json) || exit 1
  # Results are newest-created first; a long-open PR closed recently could fall past the page.
  n=$(print -r -- "$all" | jq 'length')
  oldest=$(print -r -- "$all" | jq -r 'min_by(.creationDate).creationDate')
  [[ $n -ge $TOP && "$oldest" > "$SINCE" ]] && print -u2 "WARN: $s page full ($n) and oldest created $oldest is after $SINCE; raise TOP"
  print -r -- "$all" | jq -r --arg since "$SINCE" '.[] | select(.closedDate >= $since)
    | [.pullRequestId, .status, .closedDate, .creationDate, .repository.name,
       (.targetRefName|sub("refs/heads/";"")), .createdBy.displayName, .title] | @tsv'
done | sort -t$'\t' -k5,5 -k3,3
