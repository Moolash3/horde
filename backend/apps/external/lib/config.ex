defmodule External.Config do
  @moduledoc """
  External Config resolution

  Each config example can be found in the api config.ex.
  """

  @spec resolve(module :: module(), key :: atom(), default :: term(), example :: term()) ::
          term() | Exception.t()
  def resolve(module, key, default, example) do
    :external
    |> Application.get_env(module)
    |> Access.get(key)
    |> Kernel.||(default)
    |> case do
      nil ->
        raise ~s(
          No #{module} #{key} configured. Add one to config:

          Example:

          config :external, #{module}, #{Atom.to_string(key)}: #{inspect(example)}
        )

      value ->
        value
    end
  end
end
