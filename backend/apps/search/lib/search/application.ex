defmodule Search.Application do
  @moduledoc """
  Elixir Applciation for search
  """

  use Application

  def start(_type, _args) do
    children = []

    opts = [strategy: :one_for_one, name: Search.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
