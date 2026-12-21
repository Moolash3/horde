defmodule Horde.Factory do
  @moduledoc """
  Test Factories
  """

  use ExMachina.Ecto, repo: Horde.Repo

  defdelegate user_factory(user), to: Horde.UserFactory
end
