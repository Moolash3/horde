defmodule Api.Guardian do
  @moduledoc """
  Guardian funcs
  """

  use Guardian, otp_app: :api

  @spec subject_for_token(user :: Horde.User.t(), claims :: term()) ::
          {:ok, String.t()} | {:error, String.t()}
  def subject_for_token(%Horde.User{} = user, _claims) do
    {:ok, user.id}
  end

  def subject_for_token(_user, _claims), do: {:error, "Resource not found"}

  @spec resource_from_claims(claims :: map()) :: {:ok, Horde.User.t()}
  def resource_from_claims(claims) do
    id = claims["sub"]
    resource = Horde.Repo.get(Horde.User, id)
    {:ok, resource}
  end
end
