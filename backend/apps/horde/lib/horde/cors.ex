defmodule Horde.Cors do
  @moduledoc """
  Returns regexes for cors.
  """

  @doc """
  Returns a regex that matches allowed origins.
  """
  @spec origin() :: String.t()
  def origin() do
    origin(host())
  end

  @spec origin(host :: String.t()) :: String.t()
  def origin(host) do
    host
    |> validate_host()
    |> Regex.escape()
    |> (&"^(https?:\/\/(.+\\.)?#{&1}:?\\d*$)").()
    |> Regex.compile()
    |> case do
      {:ok, regex} -> regex
      {:error, _reason} -> raise "origin not configured."
    end
  end

  @spec host() :: String.t()
  def host() do
    Application.get_env(:horde, :host, "horde")
  end

  @host_error "invalid HOST env. valid: 'horde'"

  defp validate_host(host) do
    cond do
      host =~ ":" -> raise @host_error
      host =~ "/" -> raise @host_error
      true -> host
    end
  end
end
