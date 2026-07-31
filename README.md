# elixir_template

A GitHub template for starting Elixir projects without re-doing the boring
parts. It deliberately contains **no mix project** — `mix new`, `mix phx.new`,
and friends differ too much per project to pre-bake, and all of them run fine
on top of this repo. What it does contain is everything generator-agnostic:

- **CI** (`.github/workflows/ci.yml`) — compile with warnings-as-errors,
  format check, unused/retired dependency audits, tests, and auto-detected
  Credo + Dialyzer jobs. It skips itself gracefully until a mix project
  exists, so the bare template stays green.
- **Version pinning** (`.tool-versions`) — single source of truth for
  Erlang/Elixir, read by asdf/mise locally and `erlef/setup-beam` in CI.
- **Agent guidance** (`AGENTS.md`, with `CLAUDE.md` pointing at it) and Claude
  Code permissions for common mix tasks (`.claude/settings.json`).
- **A `/bootstrap` skill** (`.claude/skills/bootstrap/`) — run it in Claude
  Code and it interviews you about the project, picks the right generator
  command, runs it, and does the whole post-bootstrap checklist below for you.
- **Repo hygiene** — Elixir/Phoenix `.gitignore`, `.editorconfig`, Dependabot
  for Hex + GitHub Actions, PR template.

## Starting a new project

1. **Create the repo from this template**

   ```sh
   gh repo create my_app --template <owner>/elixir_template --private --clone
   cd my_app
   ```

   Then either run `/bootstrap` in Claude Code (which automates steps 2–5),
   or continue manually:

2. **Run a generator in place** (pick one):

   ```sh
   mix new . --app my_app --sup          # plain OTP app
   mix phx.new . --app my_app            # Phoenix (add --no-ecto etc. to taste)
   mix igniter.new my_app ...            # igniter-based setups
   ```

   When the generator asks to overwrite `README.md`, say yes (then rewrite it
   for your project). If it asks about `.gitignore`, **keep the template's**
   or merge — the generated one is a subset.

3. **Add the QA deps** the CI auto-detects:

   ```elixir
   # mix.exs deps
   {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
   {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
   ```

   And point Dialyzer's PLTs at the path CI caches, plus a `check` alias that
   mirrors CI locally:

   ```elixir
   def project do
     [
       # ...
       dialyzer: [plt_file: {:no_warn, "priv/plts/dialyzer.plt"}],
       aliases: aliases()
     ]
   end

   defp aliases do
     [
       check: [
         "deps.unlock --check-unused",
         "hex.audit",
         "compile --warnings-as-errors",
         "format --check-formatted",
         "credo --strict",
         "test"
       ]
     ]
   end
   ```

   Then `mix credo.gen.config` for a `.credo.exs`, and add `priv/plts/` to
   `.gitignore`.

4. **Trim CI to fit.** If the project doesn't use Ecto + Postgres, delete the
   `services:` block in `.github/workflows/ci.yml`. The Credo and Dialyzer
   steps turn themselves on/off based on `mix.exs`, so leave those alone.

5. **Update the docs.** Rewrite this README, and fill in the "Project
   overview" section of `AGENTS.md` (deleting its template note).

## Versions

Pinned in [`.tool-versions`](.tool-versions). Bump there; local tooling
(asdf/mise) and CI both follow it. Elixir builds are OTP-specific — keep the
`-otp-NN` suffix in sync with the Erlang major version.
