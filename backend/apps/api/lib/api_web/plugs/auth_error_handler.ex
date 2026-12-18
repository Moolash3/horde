defmodule ApiWeb.AuthErrorHandler do
  @moduledoc """
  Auth error handler
  """

  import Plug.Conn

  @behaviour Guardian.Plug.ErrorHandler

  @impl Guardian.Plug.ErrorHandler
  def auth_error(conn, {type, _reason}, _opts) do
    body = JSON.encode!(%{message: to_string(type)})
    send_resp(conn, 401, body)
  end
end
