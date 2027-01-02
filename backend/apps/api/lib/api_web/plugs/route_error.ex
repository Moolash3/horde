defmodule ApiWeb.Plugs.RouteError do
  @moduledoc """
  Errors on non / routes
  """

  @behaviour Plug

  @impl Plug
  def init(options), do: options

  @known_api_paths [
    "/",
    "/gql",
    "/graphiql/public",
    "/search/multi-search",
    "/auth/credential",
    "/auth/credential/validate",
    "/auth/register_key",
    "/auth/register",
    "/auth/register/validate",
    "/auth/logout"
  ]

  @impl Plug
  def call(conn, _opts) do
    case conn.request_path in @known_api_paths do
      true ->
        conn

      false ->
        conn
        |> Phoenix.Controller.text("Not Found")
        |> Plug.Conn.halt()
    end
  end
end
