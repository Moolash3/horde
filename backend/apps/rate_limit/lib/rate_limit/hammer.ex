defmodule RateLimit.Hammer do
  @moduledoc """
  Interface for hammer.
  """

  case Application.compile_env(:rate_limit, :env) do
    :test ->
      use Hammer, backend: :ets

    _ ->
      use Hammer, backend: Hammer.Redis
  end
end
