defmodule ApiWeb.Plugs.Session do
  @moduledoc """
  Global Tiltify Session Configuration

  This Plug wraps Plug.Session so that the cookie's domain key and secure
  attributes can be configured at runtime.
  """

  @behaviour Plug

  @impl Plug
  def init(opts) when is_list(opts) do
    opts
  end

  @impl Plug
  def call(%Plug.Conn{} = conn, opts) when is_list(opts) do
    opts
    |> Keyword.put_new(:store, :cookie)
    |> Keyword.put_new(:domain, domain())
    |> Keyword.put_new(:secure, secure())
    |> Keyword.put_new(:http_only, true)
    |> Keyword.put_new(:key, "_horde_session_key")
    |> Keyword.put_new(:signing_salt, "iQPfg+5O")
    |> Plug.Session.init()
    |> then(&Plug.Session.call(conn, &1))
  end

  defp domain() do
    ".#{Application.get_env(:horde, :host)}"
  end

  defp secure() do
    Application.get_env(:horde, :release, false)
  end
end
