defmodule ApiWeb.CredentialController do
  @moduledoc """
  Controller for passkey authentication
  """

  use ApiWeb, :controller

  require Ecto.Query

  @spec index(conn :: Plug.Conn.t(), params :: map()) :: Plug.Conn.t()
  def index(conn, %{"email" => email}) do
    case RateLimit.Hammer.hit("credential_auth_challenge_rate:#{email}", 5000, 5) do
      {:allow, _count} ->
        allow_credentials = allow_credentials(email)
        challenge = Wax.new_authentication_challenge(allow_credentials: allow_credentials)

        conn
        |> put_session(:authentication_challenge, challenge)
        |> put_status(200)
        |> json(%{
          with_webauthn: true,
          challenge: Base.encode64(challenge.bytes),
          rp_id: challenge.rp_id,
          cred_ids: Enum.map(allow_credentials, fn {id, _cose_key} -> id end),
          status: 200
        })

      _ ->
        conn
        |> put_status(422)
        |> json(%{error: "Unable to authenticate."})
    end
  end

  defp allow_credentials(email) do
    Horde.User
    |> Ecto.Query.join(:inner, [u], c in assoc(u, :user_credentials))
    |> Ecto.Query.where([u], u.email == ^email)
    |> Ecto.Query.select([_u, c], c)
    |> Horde.Repo.all()
    |> Enum.map(fn cred -> {cred.key_id, cred.cose_key} end)
  end

  @spec validate(conn :: Plug.Conn.t(), params :: map()) :: Plug.Conn.t()
  def validate(conn, %{
        "webauthn" => %{
          "clientDataJSON" => client_data_json,
          "authenticatorData" => authenticator_data_b64,
          "sig" => sig_b64,
          "rawID" => credential_id,
          "type" => "public-key",
          "userHandle" => maybe_user_handle_b64
        }
      }) do
    authenticator_data_raw = Base.decode64!(authenticator_data_b64)
    sig_raw = Base.decode64!(sig_b64)
    maybe_user_handle = Base.decode64!(maybe_user_handle_b64)
    challenge = get_session(conn, :authentication_challenge)
    credentials_from_user_id = credentials_from_user_id(maybe_user_handle)
    cred_id_aaguid_mapping = aaguid_credentials(credentials_from_user_id)

    with {:allow, _count} <-
           RateLimit.Hammer.hit("credential_auth_rate:#{maybe_user_handle}", 5000, 5),
         {:ok, _} <-
           Wax.authenticate(
             credential_id,
             authenticator_data_raw,
             sig_raw,
             client_data_json,
             challenge,
             format_credentials(credentials_from_user_id)
           ),
         :ok <- check_authenticator_status(credential_id, cred_id_aaguid_mapping, challenge),
         user <- Horde.Repo.get(Horde.User, maybe_user_handle),
         {:ok, jwt, _claims} <- Api.Guardian.encode_and_sign(user) do
      conn
      |> put_status(201)
      |> json(%{token: jwt})
    else
      {:error, _error} ->
        conn
        |> put_status(422)
        |> json(%{error: "Unable to authenticate."})

      {:deny, _count} ->
        conn
        |> put_status(422)
        |> json(%{error: "Unable to authenticate."})
    end
  end

  defp credentials_from_user_id(user_id) do
    Horde.UserCredential
    |> Ecto.Query.where([uc], uc.user_id == ^user_id)
    |> Ecto.Query.select([uc], %{key_id: uc.key_id, cose_key: uc.cose_key, aaguid: uc.aaguid})
    |> Horde.Repo.all()
  end

  defp aaguid_credentials(credentials) do
    credentials
    |> Enum.map(fn cred ->
      {cred.key_id, cred.aaguid}
    end)
  end

  defp format_credentials(credentials) do
    credentials
    |> Enum.map(fn cred ->
      {cred.key_id, cred.cose_key}
    end)
  end

  defp check_authenticator_status(_credential_id, [], _challenge), do: :ok

  defp check_authenticator_status(credential_id, cred_id_aaguid_mapping, challenge) do
    case cred_id_aaguid_mapping[credential_id] do
      nil ->
        :ok

      aaguid ->
        case Wax.Metadata.get_by_aaguid(aaguid, challenge) do
          {:ok, _} ->
            :ok

          {:error, _} = error ->
            error
        end
    end
  end
end
