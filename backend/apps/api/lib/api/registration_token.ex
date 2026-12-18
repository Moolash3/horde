defmodule Api.RegistrationToken do
  @moduledoc """
  Handles token creation, verification, and side effects for registration.
  """

  @context ApiWeb.Endpoint
  @secret "registration_token"
  @opts [max_age: 600]

  @spec create(email :: String.t(), username :: String.t()) :: String.t()
  def create(email, username) do
    Phoenix.Token.sign(@context, @secret, "#{email}:#{username}")
  end

  @spec verify(token :: String.t()) :: {:ok, String.t()} | {:error, String.t()}
  def verify(token) do
    case Phoenix.Token.verify(@context, @secret, token, @opts) do
      {:ok, email_and_username} -> {:ok, email_and_username}
      {:error, _} -> {:error, "invalid or expired"}
    end
  end
end
