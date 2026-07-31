---
name: bootstrap
description: Bootstrap this Elixir template into a real project. Asks a few questions about what you're building, picks the right generator (mix new / phx.new and flags), runs it, and wires up Credo, Dialyzer, and the CI-mirroring check alias. Use when the repo has no mix.exs yet and the user wants to start their project.
argument-hint: "[optional app name]"
---

# Bootstrap an Elixir project from this template

Turn this template repo into a real Elixir project: determine the right
generator command by asking the user, run it safely, then apply the
post-bootstrap wiring from README.md.

## 1. Preflight

- If `mix.exs` already exists in the repo root, stop and tell the user the
  project is already bootstrapped.
- Confirm `mix` is available and the versions in `.tool-versions` are
  installed (`mix --version`). If not, suggest `mise install` / `asdf install`
  and stop.

## 2. Ask what they're building

Use AskUserQuestion. First round (skip the app-name question if the user
passed a name as the skill argument):

1. **Project type** — options:
   - "Phoenix web app" — full phx.new: HTML, LiveView, assets
   - "Phoenix JSON API" — phx.new `--no-html --no-assets`
   - "Supervised OTP app" — `mix new --sup`; long-running processes, no web layer
   - "Library" — plain `mix new`; code meant to be published/embedded
2. **App name** — offer the repo directory name converted to snake_case as
   the recommended option. The name must match `^[a-z][a-z0-9_]*$`. If the
   user picks "Other", validate what they type.

Second round, only for the two Phoenix types:

1. **Database** — Postgres (recommended, matches CI's service container),
   SQLite (`--database sqlite3`), MySQL (`--database mysql`), or none
   (`--no-ecto`).
2. **Extras** (multiSelect) — "Binary IDs (--binary-id)", "Umbrella app
   (--umbrella)", "Skip mailer (--no-mailer)", "Skip dashboard
   (--no-dashboard)".

Don't ask more than these two rounds. Anything else stays at generator
defaults.

## 3. Compose and run the generator

Map answers to a command:

| Type | Command |
| --- | --- |
| Library | `mix new APP` |
| Supervised OTP app | `mix new APP --sup` |
| Phoenix web app | `mix phx.new APP [db/extras flags]` |
| Phoenix JSON API | `mix phx.new APP --no-html --no-assets [db/extras flags]` |

For Phoenix: check the archive first (`mix archive` lists `phx_new`); install
with `mix archive.install hex phx_new --force` if missing.

**Never run the generator directly in the repo root** — generators prompt
interactively on file conflicts, which hangs in a non-interactive shell.
Instead:

1. Tell the user the exact command you settled on.
2. Run it in the scratchpad directory (for phx.new, answer the "fetch and
   install dependencies?" prompt by piping: `echo n | mix phx.new ...`).
3. Merge the generated `APP/` directory into the repo root:
   - `README.md`: replace the template's with the generated one for now
     (it gets rewritten in step 5).
   - `.gitignore`: keep the template's; diff against the generated one and
     append any lines the template lacks.
   - Everything else: copy over (e.g. `rsync -a --exclude .git` from the
     generated dir), then delete the temp copy.
4. Run `mix deps.get`, then `mix compile` and `mix test` to prove the
   generated project is healthy before touching it further.

## 4. Wire up QA tooling (mirrors README.md)

1. Add to deps in `mix.exs`:
   ```elixir
   {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
   {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
   ```
2. In `project/0`, add `dialyzer: [plt_file: {:no_warn, "priv/plts/dialyzer.plt"}]`
   and a `check` alias:
   ```elixir
   check: [
     "deps.unlock --check-unused",
     "hex.audit",
     "compile --warnings-as-errors",
     "format --check-formatted",
     "credo --strict",
     "test"
   ]
   ```
   (Phoenix projects already have `aliases()` — merge, don't replace.)
3. `mix deps.get`, then `mix credo.gen.config`.
4. Append `/priv/plts/` to `.gitignore`.
5. If the project does **not** use Ecto + Postgres, delete the `services:`
   block and `postgres` comment reference from `.github/workflows/ci.yml`.
6. Run `mix format`, then `mix check`. Fix anything it flags (a fresh credo
   `--strict` run may surface generator nits — fix trivial ones, note the rest
   to the user rather than suppressing them).

## 5. Update the docs

- `AGENTS.md`: delete the "About this repo" template paragraph; fill in
  "Project overview" with one paragraph based on the user's answers.
- `README.md`: rewrite for the actual project (name, one-line description,
  how to run it, link to `mix check`). Drop all template-bootstrap content.

## 6. Finish

Summarize: the generator command used, files merged, QA tooling added, and
`mix check` result. Offer to commit — do not commit unless the user agrees.
