defmodule ApiWeb.CredentialController do
  use ApiWeb, :controller

  def index(conn, _params) do
    challenge = Wax.new_authentication_challenge()

    conn
    |> put_session(:authentication_challenge, challenge)
    |> render("credential.html",
      login: nil,
      with_webauthn: true,
      challenge: Base.encode64(challenge.bytes),
      rp_id: challenge.rp_id,
      cred_ids: []
    )
  end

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

    cred_id_aaguid_mapping =
      get_session(conn, :cred_id_aaguid_mapping) ||
        cred_mapping_from_user_handle(maybe_user_handle)

    with {:ok, _} <-
           Wax.authenticate(
             credential_id,
             authenticator_data_raw,
             sig_raw,
             client_data_json,
             challenge,
             credentials_from_user_id
           ),
         :ok <- check_authenticator_status(credential_id, cred_id_aaguid_mapping, challenge) do
      conn =
        if get_session(conn, :login) do
          conn
        else
          put_session(conn, :login, "asdf")
        end

      conn
      |> put_session(:authenticated, true)
      |> put_flash(:info, "Successfully authenticated with WebAuthn")
      |> redirect(to: "/me")
    else
      {:error, e} ->
        conn
        |> put_flash(:error, "Authentication failed (error: #{Exception.message(e)})")
        |> index(%{})
    end
  end

  defp credentials_from_user_id(user_id) do
    # for {_, _, cred_id, cose_key, _} <- WaxDemo.User.get_by_user_id(user_id) do
    # {cred_id, cose_key}
    # end
    user_id
  end

  defp cred_mapping_from_user_handle(user_id) do
    # for {_, _, cred_id, _, maybe_aaguid} <- WaxDemo.User.get_by_user_id(user_id), into: %{} do
    # {cred_id, maybe_aaguid}
    # end
    user_id
  end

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
