defmodule Authorizer.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @not_initialized %{account: %{}, violations: [], transactions: []}

  def start(_type, _args) do
    children = [
      # Starts a worker by calling: Authorizer.Worker.start_link(arg)
      {Authorizer.Service.Account, @not_initialized}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Authorizer.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
