defmodule Api.Authorization do
  @moduledoc """
  Public interface to the Authorization context

  This context is responsible for ALL authorization, so if you need to use
  other functions that are not exported here, it's probably a red flag.
  """

  defdelegate get(scope, user), to: __MODULE__.Permission, as: :get
end
