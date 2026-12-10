---
name: review-repo
description: >-
  Review the whole current repository, reporting only actionable issues.
  Manual invocation only.
---

# Review Repository

Read and follow [shared review rules](../review-rules.md).
Complete their preflight before inspecting the review target.

## Review Target

Review the entire tracked codebase in the current worktree, including tests,
configuration, scripts, and documentation relevant to correctness. Do not limit
the review to Git changes. Exclude `.git`, ignored build output, vendored
dependencies, and generated files unless repository instructions explicitly
make them review targets.

Start with repository instructions and architecture, then inspect components and
their interactions systematically.
