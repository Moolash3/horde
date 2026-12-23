defmodule ApiWeb.RegisterKeyController do
  @moduledoc """
  Controller to register passkeys
  """

  use ApiWeb, :controller

  @spec index(conn :: Plug.Conn.t(), params :: map()) :: Plug.Conn.t()
  def index(conn, _params) do
    case Util.get_in(conn, [:private, :authorization_context, :user]) do
      %Horde.User{} = user ->
        challenge = Wax.new_registration_challenge([])

        conn
        |> put_session(:challenge, challenge)
        |> put_session(:user_id, user.id)
        |> put_status(200)
        |> json(%{
          challenge: Base.encode64(challenge.bytes),
          rp_id: challenge.rp_id,
          user_id: user.id,
          attestation: challenge.attestation,
          status: 200
        })

      nil ->
        conn
        |> put_status(422)
        |> json(%{error: "Unable to authenticate."})
    end
  end

  @spec validate(conn :: Plug.Conn.t(), params :: map()) :: Plug.Conn.t()
  def validate(conn, %{
        "key" => %{
          "attestationObject" => attestation_object_b64,
          "clientDataJSON" => client_data_json,
          "rawID" => raw_id_b64,
          "type" => "public-key"
        }
      }) do
    user_id = get_session(conn, :user_id)

    case Util.get_in(conn, [:private, :authorization_context, :user]) do
      %Horde.User{} = user when user.id == user_id ->
        challenge = get_session(conn, :challenge)
        attestation_object = Base.decode64!(attestation_object_b64)

        case Wax.register(attestation_object, client_data_json, challenge) do
          {:ok, {authenticator_data, _result}} ->
            maybe_aaguid = Wax.AuthenticatorData.get_aaguid(authenticator_data)

            Horde.UserCredential.register_new_cose_key(
              user,
              raw_id_b64,
              Util.get_in(authenticator_data, [:attested_credential_data, :credential_public_key]),
              maybe_aaguid
            )

            conn
            |> put_status(200)

          {:error, _e} ->
            conn
            |> put_status(500)
            |> json(%{error: "Key registration failed"})
        end

      _ ->
        conn
        |> put_status(403)
    end
  end
end
