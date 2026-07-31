# OpenMacro

A Phoenix web application (HTML + LiveView) backed by Postgres.

## Requirements

- Erlang and Elixir at the versions pinned in [`.tool-versions`](.tool-versions)
  (install with [mise](https://mise.jdx.dev) or [asdf](https://asdf-vm.com):
  `mise install` / `asdf install`)
- A Postgres server reachable on `localhost:5432` with user/password
  `postgres`/`postgres` — see [`config/dev.exs`](config/dev.exs) and
  [`config/test.exs`](config/test.exs) to change that. If you don't have one
  locally:

  ```sh
  docker run -d --name openmacro-pg \
    -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=postgres \
    -p 5432:5432 postgres:17
  ```

## Getting started

```sh
mix setup        # fetch deps, create and migrate the database, build assets
mix phx.server   # or: iex -S mix phx.server
```

Then visit [`localhost:4000`](http://localhost:4000).

## Development

| Task | Command |
| --- | --- |
| Full CI-mirroring check | `mix check` |
| Run tests | `mix test` |
| Run one test | `mix test test/path/to/file_test.exs:LINE` |
| Format | `mix format` |
| Lint | `mix credo --strict` |
| Type check | `mix dialyzer` |
| Reset the database | `mix ecto.reset` |

`mix check` runs the same steps CI does, in the same order — unused-dep check,
hex audit, compile with `--warnings-as-errors`, format check, `credo --strict`,
and the test suite. Run it before pushing.

Dialyzer runs as a separate CI job. Its PLTs are written to `priv/plts/`
(gitignored); the first `mix dialyzer` run builds them and takes a while.

Conventions and architecture notes for both humans and coding agents live in
[`AGENTS.md`](AGENTS.md).

## Deployment

See the Phoenix [deployment guides](https://phoenix.hexdocs.pm/deployment.html).

## Learn more

- Guides: https://phoenix.hexdocs.pm/overview.html
- Docs: https://phoenix.hexdocs.pm
- Forum: https://elixirforum.com/c/phoenix-forum
