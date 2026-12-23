defmodule Horde.UserFactory do
  @moduledoc """
  ExMachina Factory for `Horde.User`
  """

  @doc """
  Used to insert `Horde.User`

  ## Examples

  ```elixir
  insert(:user)
  ```
  """
  @spec user_factory(
          attrs :: %{
            optional(atom()) => term()
          }
        ) :: Horde.Factory.t()
  def user_factory(attrs) do
    %Horde.User{}
    |> Kernel.struct(defaults())
    |> ExMachina.merge_attributes(attrs)
    |> ExMachina.evaluate_lazy_attributes()
  end

  defp defaults() do
    %{}
    |> Map.put(:username, ExMachina.sequence(Faker.Internet.user_name()))
    |> Map.put(:email, Faker.Internet.email())
  end
end
