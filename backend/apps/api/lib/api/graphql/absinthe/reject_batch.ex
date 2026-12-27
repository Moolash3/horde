defmodule Api.Graphql.Absinthe.RejectBatch do
  @moduledoc """
  Plug that rejects batched GraphQL requests, allowing one operation per request.

  Absinthe.Plug treats a `_json` param (JSON array body or `_json` query param) and a
  multipart `operations` param as batches. See absinthe-graphql/absinthe_plug#252.
  """

  @behaviour Plug

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(%Plug.Conn{params: %{"_json" => _}} = conn, _opts), do: reject(conn)
  def call(%Plug.Conn{params: %{"operations" => _}} = conn, _opts), do: reject(conn)
  def call(%Plug.Conn{} = conn, _opts), do: conn

  defp reject(%Plug.Conn{} = conn) do
    conn
    |> Plug.Conn.put_resp_content_type("application/json")
    |> Plug.Conn.send_resp(422, error())
    |> Plug.Conn.halt()
  end

  defp error() do
    JSON.encode!(%{
      "data" => nil,
      "errors" => [
        %{
          "key" => "batching_not_allowed",
          "message" =>
            "Batched GraphQL requests are not supported. Send one operation per request."
        }
      ]
    })
  end
end
