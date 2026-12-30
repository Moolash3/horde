defmodule Horde.UserCredentialFactory do
  @moduledoc """
  ExMachina Factory for `Horde.UserCredential`
  """

  @doc """
  Used to insert `Horde.UserCredential`

  ## Examples

  ```elixir
  insert(:user_credential)
  ```
  """
  @spec user_credential_factory(
          attrs :: %{
            optional(atom()) => term()
          }
        ) :: Horde.UserCredential.t()
  def user_credential_factory(attrs) do
    %Horde.UserCredential{}
    |> Kernel.struct(defaults())
    |> ExMachina.merge_attributes(attrs)
    |> ExMachina.evaluate_lazy_attributes()
  end

  defp defaults() do
    %{}
  end
end
