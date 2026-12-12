---
name: git-issue-implement
description: >-
  Implement a git-native-issue in a worktree. Manual invocation only.
---

# git-issue-implement [issue_id]

- If `issue_id` isn't provided and we haven't just talked or created a specific
  issue - stop here and ask for the issue id
- Read the issue `git issue show <issue-id>`
- Ask all questions you can identify that require my attention **in advance**.
  After that, proceed independently using reasonable assumptions, only ask
  additional questions if genuinely blocked
- Work on the issue in a separate Git worktree with a dedicated branch
- Create the worktree under `./var/worktrees/`
- Do all implementation and testing inside the new worktree
- Do not modify files or switch branches in the current worktree
- Leave the worktree in place when finished
- Create `./implementation-plan.md` with only content being the full step
  checklist, using `[.]` for in progress items, don't commit this file
- Follow the plan to completion, committing each logical completed step and
  keeping the plan in sync
