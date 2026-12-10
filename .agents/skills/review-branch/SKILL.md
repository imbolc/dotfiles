---
name: review-branch
description: >-
  Review the current Git branch against the repository's main branch,
  reporting only actionable issues. Manual invocation only.
---

# Review Branch

Read and follow [shared review rules](../review-rules.md).
Complete their preflight before inspecting the review target.

## Review Target

Determine the repository's main branch from local Git configuration and refs,
preferring the configured remote default branch, then `main`, then `master`. Do
not fetch or mutate refs.

Require the current branch to differ from the main branch. If it does not,
report that there is no branch diff to review and stop.

Review the committed branch diff from the merge base through `HEAD`. Do not
silently substitute the latest commit or include unrelated uncommitted changes.
Read enough surrounding and related code to validate the change in context.
