defmodule Horde.Url do
  @moduledoc """
  Url functions
  """

  @spec host() :: String.t()
  def host() do
    :horde
    |> Application.get_env(:url)
    |> URI.new!()
    |> Map.get(:host)
  end

  @spec url(subdomain :: String.t()) :: String.t()
  def url(subdomain) do
    url = Application.get_env(:horde, :url)

    with uri <- URI.parse(url),
         host <- uri.host,
         authority <- uri.authority,
         uri <- Map.put(uri, :host, "#{subdomain}.#{host}"),
         uri <- Map.put(uri, :authority, "#{subdomain}.#{authority}") do
      URI.to_string(uri)
    end
  end

  @spec url() :: String.t()
  def url() do
    Application.get_env(:horde, :url)
  end

  @spec valid_auth_redirect_url?(url :: String.t()) :: boolean()
  def valid_auth_redirect_url?(url) when is_binary(url) and byte_size(url) > 0 do
    uri = URI.parse(url)
    redirect_host = "#{uri.scheme}://#{uri.host}"

    host()
    |> Regex.escape()
    |> valid_host_regex()
    |> Regex.compile()
    |> case do
      {:ok, regex} -> Regex.match?(regex, redirect_host)
      {:error, _reason} -> false
    end
  end

  @doc """
  Matches same-origin URLs for the current host
  Allows any subdomain, an optional port, and either http or https.

  ^             — start of string
  https?        — "http" with an optional "s"
  ://         — literal "://"
  (.+.)?       — optional subdomain: one or more characters followed by a dot
  HOSTNAME      — the literal hostname to match (injected at runtime)
  :?            — optional colon (precedes a port number)
  \d*           — zero or more digits (the port number, e.g. 3000)
  $             — end of string

  Flags: g (global, match all), i (case-insensitive)
  """
  @spec valid_host_regex(string :: String.t()) :: String.t()
  def valid_host_regex(string) do
    "^(https?:\/\/(.+\\.)?#{string}:?\\d*$)"
  end
end
