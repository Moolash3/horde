defmodule ApiWeb.RegistrationController do
  @moduledoc """
  Registers and validates new user accounts.

  The flow is as follows
  1. Email gets sent with token link
  1. Validates token before creating a new user account
  1. If the user supports passkey authentication 
  prompt to create passkey.
  1. Authentication and account creation successful
  """

  use ApiWeb, :controller

  @doc """
  Creates a token and sends it to the email for verification
  """
  @spec index(
          conn :: Plug.Conn.t(),
          params :: %{required(:email) => String.t(), required(:username) => String.t()}
        ) :: Plug.Conn.t()
  def index(conn, %{"email" => email, "username" => username}) do
    case RateLimit.Hammer.hit("create_account_rate:#{email}", 60_000, 1) do
      {:allow, _count} ->
        token = Api.RegistrationToken.create(email, username)

        token
        |> build_url()
        |> send_email(email)

        conn
        |> put_status(200)
        |> json(%{
          message: "Email sent to #{email}.",
          status: 200
        })

      {:deny, _limit} ->
        conn
        |> put_status(429)
        |> json(%{message: "rate limit exceeded", status: 429})
    end
  end

  def create(conn, _params),
    do:
      conn
      |> put_status(404)
      |> json(%{message: "invalid request", status: 404})

  defp send_email(url, email) do
    Horde.Mailer.Email.Registration.send(email, url)
  end

  defp build_url(token) do
    "#{Horde.Url.url()}/auth/register/validate?token=#{token}"
  end

  @doc """
  Takes a token and validates it for authentication
  """
  @spec validate(conn :: Plug.Conn.t(), params :: %{required(:token) => String.t()}) ::
          Plug.Conn.t()
  def validate(conn, %{"token" => token}) do
    case Api.RegistrationToken.verify(token) do
      {:ok, email_and_username} ->
        with {:ok, user} <- create_user(email_and_username),
             {:ok, jwt, _claims} <- Api.Guardian.encode_and_sign(user) do
          conn
          |> put_status(201)
          |> json(%{
            token: jwt
          })
        end

      _ ->
        conn
        |> put_status(403)
        |> json(%{message: "token invalid or expired", status: 403})
    end
  end

  def verify(conn, _params) do
    conn
    |> put_status(400)
    |> json(%{message: "token invalid", status: 400})
  end

  defp create_user(email_and_username) do
    [email, username] = String.split(email_and_username, ":")

    %{email: email, username: username}
    |> Horde.User.create_changeset()
    |> Horde.Repo.insert()
    |> case do
      {:ok, user} -> user
      any -> any
    end
  end
end
