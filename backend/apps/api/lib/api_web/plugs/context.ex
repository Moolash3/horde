defmodule ApiWeb.Plugs.Context do
  @moduledoc """
  Plug to assign the Authorization.Context

  This will assign the authorization context to both the Conn's private data
  and the Absinthe context.
  """

  @behaviour Plug

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(%Plug.Conn{} = conn, _opts) do
    user = build_user_context(conn)
    context = Api.Authorization.Context.from_conn(conn, user)

    conn
    |> Plug.Conn.assign(:current_user, user)
    |> Plug.Conn.put_private(:authorization_context, context)
    |> Absinthe.Plug.put_options(context: %{authorization_context: context})
  end

  defp build_user_context(conn) do
    with token <- Api.Guardian.Plug.current_token(conn),
         {:ok, _claims} <- Api.Guardian.decode_and_verify(token),
         {:ok, %Horde.User{} = user, _claims} <-
           Api.Guardian.resource_from_token(token) do
      user
    else
      _ -> nil
    end
  end
end
