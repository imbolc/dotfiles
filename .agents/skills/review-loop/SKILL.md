---
name: review-loop
description: Review in a loop. Manual invocation only.
---

# review-loop [target]

Possible targets:

- `branch` (default if no target is provided): review changes of the current
  branch
- `repo`: review the whole repository

Any other target is used directly as the review instruction.

Start the clean-review streak at `0` and repeat until it reaches `2`:

1. Spawn a fresh read-only subagent using the same model and reasoning effort
   as the current session (when selectable). Pass the review instruction, tell
   it to review by static inspection without running tests or checks, and ask
   it to report only actionable issues. Wait for the result
2. Evaluate each reported finding against the codebase
3. If there are valid findings: address every valid finding and commit the
   fixes
4. If any fix changes behavior, reset the streak to `0`. Otherwise increment
   it by `1`: a review is clean when it has no valid findings or its fixes
   only touch style, naming or documentation

Stop once the streak reaches `2` and summarize the iterations, fixes committed,
and any rejected findings.
