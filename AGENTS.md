# Repo instructions

These instructions apply only to the dotfiles repo at `~`; ignore them in
nested repos such as `~/proj/*`.

This is a public repo, **never add and always alarm if you find any sensitive or
private data in it**

## .agents/skills

This folder is shared across agents, so keep skills agent-agnostic:

- Describe actions generically ("prompt the user", "spawn a subagent",
  "read the file"); never reference agent/vendor names, internal tool names,
  model IDs, harness CLI flags, or `$skill`/`/skill` invocation prefixes
- Keep every behavioral requirement in `SKILL.md` using standard `name` and
  `description` frontmatter, without agent-specific metadata files; mark
  explicit-only skills with `Manual invocation only.` in `description`
- Put single-agent skills in that agent's own directory (e.g.
  `~/.codex/skills`), not in `.agents/skills`
- Keep cross-skill links relative inside `.agents/skills` (so symlinked skill
  roots like `~/.claude/skills` resolve cleanly); reference shared files outside
  `.agents/skills` by home path (e.g. `~/.agents/AGENTS.md`), not `../../`

## Tests

Don't add permanent tests to this repo. If you need tests for your task, don't
forget to remove them when your task is done.

## Git

- After changes, suggest a commit message and ask if you should commit the
  changes
