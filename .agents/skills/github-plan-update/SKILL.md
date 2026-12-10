---
name: github-plan-update
description: "Update GitHub plan. Manual invocation only."
---

# github-plan-update [issue_id]

## Preflight

- Use the supplied `issue_id` when provided; otherwise resolve the current issue
  from the conversation or the issue linked to the current branch's PR
- Ask for the issue ID only if the target is missing or ambiguous
- Use [tmux-rename-window](../tmux-rename-window/SKILL.md) with `plan<issue_id>`

## Goal

The first issue message contains implementation plan. Your job is to integrate
relevant findings from the comments into the plan.

## Ensure the plan is relevant

Check the current plan and ensure it's still relevant to the code in the `main`
branch. Make sure the plan is unambiguous and leaves no open questions for the
implementer.

If you can't resolve some parts yourself or are sure they require my approval,
stop and ask questions one at a time. Phrase them simply from the user's
perspective, avoid excessive technical details, explain the trade-offs clearly,
and mark the recommended option.

Don't proceed to the next section until the current plan is clear.

## Integrate findings

Loop, processing one comment completely before moving to the next, so the
integration progress isn't lost if you stop at any point. Update the plan before
prefixing the corresponding comment body.

- Read the first unprocessed comment
- Leave comments that only report no new findings unchanged, and skip comments
  whose entire body is already a status marker
- If the comment contains any new relevant findings that are within the issue's
  scope - integrate them into the first message plan and prefix the comment
  body with `[integrated into plan]` text
- If the comment contains no new findings prefix its body with
  `[rejected: no new findings]`
- If the comment is out of the issue scope prefix it body with
  `[rejected: out of scope]`. Ask yourself - why did the commenter didn't
  understand the scope? If you find the issue scope isn't rigid enough update
  its description in the first issue message.
- Loop until there's no unprocessed comments left
- Report how many comment's are integrated / rejected

## Review the plan

Review the final plan once more following `Ensure the plan is relevant` section.
