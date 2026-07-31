defmodule OpenMacro.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      OpenMacroWeb.Telemetry,
      OpenMacro.Repo,
      {DNSCluster, query: Application.get_env(:open_macro, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: OpenMacro.PubSub},
      # Start a worker by calling: OpenMacro.Worker.start_link(arg)
      # {OpenMacro.Worker, arg},
      # Start to serve requests, typically the last entry
      OpenMacroWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: OpenMacro.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    OpenMacroWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
