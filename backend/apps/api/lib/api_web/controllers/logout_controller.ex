defmodule ApiWeb.LogoutController do
  @moduledoc """
  Logs out a current authed user
  """

  use ApiWeb, :controller

  @spec index(conn :: Plug.Conn.t(), params :: term()) :: Plug.Conn.t()
  def index(conn, _params) do
    token = Api.Guardian.Plug.current_token(conn)
    Api.Guardian.revoke(token)

    conn
    |> Api.Guardian.Plug.sign_out()
    |> put_status(401)
    |> json(%{jwt: nil})
  end
end
