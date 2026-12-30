defmodule External.Application do
  @moduledoc """
  Starts External Service Pools for consumption
  """
  use Application

  def start(_type, _args) do
    children = [
      %{
        id: External.Meilisearch.Application,
        start: {External.Meilisearch.Application, :start, [:normal, []]}
      }
    ]

    opts = [strategy: :one_for_one, name: External.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
