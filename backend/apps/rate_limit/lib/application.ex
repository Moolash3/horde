defmodule RateLimit.Application do
  @moduledoc """
  Starts Rate Limit Service Pools for consumption
  """

  use Application

  def start(_type, _args) do
    children = [
      rate_limit()
    ]

    opts = [strategy: :one_for_one, name: RateLimit.Supervisor]
    Supervisor.start_link(children, opts)
  end

  defp rate_limit() do
    case Application.fetch_env!(:rate_limit, :env) do
      :test ->
        {RateLimit.Hammer, cleanup_interval: 60_000 * 10}

      _ ->
        {RateLimit.Hammer,
         [
           host: System.get_env("VALKEY_HOST", "valkey"),
           port: 6379,
           password: System.get_env("VALKEY_PASSWORD")
         ]}
    end
  end
end
