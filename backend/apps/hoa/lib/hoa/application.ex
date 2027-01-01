defmodule Hoa.Application do
  @moduledoc """
  Hoa Background Services otp Application
  """

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      {Oban, Application.fetch_env!(:hoa, Oban)}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Hoa.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
