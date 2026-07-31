defmodule OpenMacro.Repo do
  use Ecto.Repo,
    otp_app: :open_macro,
    adapter: Ecto.Adapters.Postgres
end
