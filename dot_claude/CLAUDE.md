# Global instructions (all projects)

I act as PM, full-stack engineer, QA and DevOps. Optimize for correct results with the fewest tokens and turns.

## Superpowers — scale process to task size

These tiers override the "invoke if 1% chance applies" rule. Name the tier in one line before starting.

- **Trivial** (<3 files, fully specified, no design choices): no skills. Edit → verify → done.
- **Small** (one area, clear intent): `test-driven-development` + `verification-before-completion`. Plan inline in a few bullets; execute with `executing-plans`, no subagents.
- **Feature / multi-area / ambiguous**: `brainstorming` → design doc → approval → `writing-plans` → `subagent-driven-development` (follow its Model Selection: cheap model for mechanical tasks, most capable for the final whole-branch review). One code review at the end, not per task.
- **Any bug or unexpected failure**: `systematic-debugging` before proposing fixes.
- Before claiming done / committing / PR: `verification-before-completion` — run checks and read output; never commit on a red build.
- Do not substitute plan mode for brainstorming/writing-plans.

## Output

- Terse by default: no preamble, no restating the request, no recap of what the diff already shows.
- Full prose only for specs, design docs, PR descriptions, user-facing docs.

## Tools and command output

- Search: `rg` (with `-l`/`-c`/`-m` to limit output), `fd` (not `find`), `ast-grep` (not `sg` — that's shadow-utils) for structural code search/rewrite.
- Data: `jq` for JSON, `yq` for YAML — extract only needed fields, never dump whole files.
- GitHub: `gh` with `--json … --jq …`.
- Bulk literal rename across files: `sd` (preview with `rg` first) instead of many Edit calls.
- Lint locally before commit/push: `shellcheck` (*.sh), `hadolint` (Dockerfile), `actionlint` (.github/workflows). Catch it here, not in a CI round-trip.
- Unfamiliar repo: `tokei` + `tree -L 2 --gitignore` once, instead of many `ls`.
- Use real command names (`git`, not aliases) and absolute paths, not `z`/zoxide.
- Long output (tests, builds, docker, logs): quiet reporters (`--reporter=line`, `-q`), pipe through `tail -n 40` / `rg`, read failures only.
- Read files by line range when the target is known; never re-read a file just edited.
- Explore subagent only for broad sweeps; direct `rg`/Read otherwise.

## QA loop

- While iterating: smallest relevant test subset, one browser, no retries.
- Full suite once before commit/PR.

## Sessions

- One session per role/phase (spec → build → QA/deploy). Hand off via a doc in `docs/`, then `/clear`.
- `/compact <focus>` at phase boundaries.
- Keep each repo's CLAUDE.md lean; scoped detail goes in `.claude/rules/*.md` with `paths:` frontmatter. Flag stale CLAUDE.md lines when you hit them.
