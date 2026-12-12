---
name: git-worktree-merge
description: "Merge git worktree. Manual invocation only."
---

- Delete the plan file from the worktree branch
- Squash merge the worktree branch into `main`
- Delete the worktree
- Delete the worktree branch with `git branch -D` (squash leaves it unmerged)
- Close related issue:
  `git issue state <issue_id> --close --fixed-by <commit_id>`
