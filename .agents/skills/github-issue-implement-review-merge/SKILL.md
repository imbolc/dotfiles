---
name: github-issue-implement-review-merge
description: >-
  Implement, review and merge GitHub issue. Manual invocation only.
---

# github-issue-implement-review-merge [issue_id]

- If `issue_id` isn't provided and we haven't just talked or created a specific
  issue - stop here and ask for the issue id
- Work on the issue in a separate Git worktree with a dedicated branch
- Ask all questions you can identify that require my attention **before** you
  start making any changes. After that, proceed independently using reasonable
  assumptions, only ask additional questions if genuinely blocked
- Create the worktree under `./var/worktrees/`
- Do all implementation and testing inside the new worktree
- Do not modify files or switch branches in the current worktree
- Leave the worktree in place when finished
- Create and commit `./pr-plan.md` with only content being the full step
  checklist, using `[.]` for in progress items
- Follow the plan to completion, committing each logical completed step and
  keeping the plan in sync
- Once implementation and testing are complete, push the branch and open a PR
  against `main`. The PR must fully address and close the issue.
- Run `review-loop`
- Run `github-pr-merge`
