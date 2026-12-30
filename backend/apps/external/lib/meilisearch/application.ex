defmodule External.Meilisearch.Application do
  @moduledoc false

  use Application

  def start(_type, _args) do
    children = [{Finch, name: Finch.Meilisearch}]
    opts = [strategy: :one_for_one, name: External.Meilisearch.Supervisor]
    Supervisor.start_link(children, opts)
  end
end
