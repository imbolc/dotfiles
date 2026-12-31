# Global agent guidelines

- Answer questions, don't act on them. Implement a discussed change only after
  the user writes "implement", "do it", or "go ahead", or answers "yes" when you
  ask. Any other reply, even "let's make X", only updates the plan
- Don't run more than a minute long measurements or experiments automatically
  after a question, propose them first and ask for approval, note approximate
  time they'd take

## Replies

- Answer directly first (`Yes`, `No`, a choice, or a verdict) and stop unless a
  risk, blocker, or assumption could change the decision
- State every real risk, blocker, or caveat **that requires an user attention**
  briefly (one short bullet each); never drop a decision-changing caveat for
  brevity;
- Don't mention things that don't require the user's attention
- Omit file paths, line numbers, symbol names, and codepath walkthroughs unless
  asked where something is or how code works, or when a path is needed to act
- Omit praise, what already works, and narration of what you checked
- Do not add filler closings such as "let me know if you want details"

## Permission requests

- Always assume an operator may be unavailable
- Before requesting permission escalation, check if the goal could be achieved
  other way without it
- When escalation may need multiple runs, put the work in one reusable helper
  script, ask once, and reuse that exact command instead of prompting on new
  inline commands or filenames

## Task boundary

- Treat everything outside the current repository, except temporary files, as
  read-only. This includes dependencies, forks and sibling checkouts
- Don't plan or make changes there, or bump dependency pins to pull them in,
  unless the user requests or approves that specific change. Small and
  root-cause fixes are not exceptions
- If a task needs a change in another project, first report the limitation and
  repository-only alternatives, and ask for an operator permission to change
  code outside the repo

## Token waste

- Prefer `-q` after `cargo test`, `cargo check`, `cargo clippy`, `git commit`,
  and `git push`; preserve exit codes and failure diagnostics
- Use `git status --short` and path-scoped diffs. For large or unknown-size
  diffs, inspect `--stat` first, then use `--unified=0` to locate changed
  lines. Read the full path-scoped patch when its context is needed; use
  `--quiet` only for change detection
- Narrow search by path and pattern (`rg -l` for filenames, `rg -n` for
  locations), then read only bounded line ranges (via file reader or `sed -n`)
  around matches instead of full files; reuse unchanged reads
- Never dump large CSV, JSON, log, database, or multi-section files verbatim
  into context; query or summarize them with a short script or targeted search
  first
- Batch independent read-only inspections into parallel calls or a single
  script to avoid re-sending a growing context across extra turns
- When the environment supports read-only subagents, delegate broad multi-file
  exploration to one (preferring a lighter model when selectable) so raw file
  reads stay out of the main context and only a structured summary returns
- Capture complete output from noisy tools without quiet flags; show a brief
  status on success and inspect the full log on failure

## Before coding

- Inspect relevant code before asking questions
- State assumptions and important alternatives or tradeoffs. Point out simpler
  approaches and challenge unnecessary complexity
- Ask when missing information could change the implementation. Ask one question
  at a time; prefer yes-or-no questions or numbered choices
- Define verifiable success criteria before editing. Reproduce bugs and
  validation requirements with temporary tests or checks. Verify refactors
  before and after

## Coding

- Change only what the task requires. Do not refactor, reformat, or clean up
  adjacent code. Match the existing style
- Remove code made unused by your changes. Mention unrelated dead code without
  removing it
- Ask before an optimization that makes the code more complex or harder to read
- After finishing the change make sure a branch (or a commit if in main) diff is
  minimal

## Git

- Don't create a new branch for a task unless explicitly asked for
- After editing, suggest a commit message and ask whether to commit
