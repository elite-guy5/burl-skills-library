# Report template

```markdown
# Weekly PR Review Patterns: Data and Analytics (M3LLC)

> [[5. wiki/tasks|→ Full task list]]

**Window:** <start> through <end>. <Excluded PR IDs already covered by the [[<previous report>|previous report]]; any late additions.>
**Repos covered (PRs found in window):** <n>. <names>
**Repos checked, no PRs in window:** <n>. <names>
**Total PRs reviewed:** <n> (<completed> completed, <abandoned> abandoned)

| Outcome | PRs |
|---|---|
| Bot review with inline findings | <n> (<total> inline findings: <by severity>) |
| Bot review, clean pass | <n> |
| No bot review, promotion-merge exception | <n> |
| No bot review, coverage gap | <n> |

Method notes: <bot identity, how status flags were read, exclusions such as Checkmarx>.

## 1. Closed Pull Requests

### <Repo> (<count>)
| PR | Closed | Title | Description | Review findings |
|---|---|---|---|---|
| #<id> | MM-DD | <title> | <one-line summary> | <Clean pass / findings with severity, status, author response, verdict> |

## 2. Patterns

### Coverage gaps (<Nth> consecutive report)
Affected **<n> PRs** ...

### False positives
Affected **<n> PRs** ...

### Duplicates
Affected **<n> PRs** ...

### Overly aggressive
Affected **<n> PRs** ...

### Valid, non-trivial catches (for balance)
- ...

## 3. Trends & Recommendations

**Trends:**
- ...

**Recommendations:**
1. ...
2. ...
```
