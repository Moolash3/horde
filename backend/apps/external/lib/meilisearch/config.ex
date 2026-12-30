defmodule External.Meilisearch.Config do
  @moduledoc """
  Meilisearch Config resolution

  Example: options

  ```elixir
  config :external, External.Meilisearch,
    api_key: "",
    search_key: "",
    api_url: "",
    http: External.Meilisearch.Req
  ```
  """

  @spec api_key(opts :: list()) :: String.t() | nil
  def api_key(opts) when is_list(opts) do
    case Keyword.fetch(opts, :api_key) do
      {:ok, api_key} when is_binary(api_key) and byte_size(api_key) > 0 ->
        api_key

      _ ->
        External.Config.resolve(module(), :api_key, nil, "")
    end
  end

  @spec search_key() :: String.t() | nil
  def search_key() do
    External.Config.resolve(module(), :search_key, nil, "")
  end

  @spec endpoint(opts :: list()) :: String.t() | nil
  def endpoint(opts) when is_list(opts) do
    case Keyword.fetch(opts, :api_url) do
      {:ok, api_url} when is_binary(api_url) and byte_size(api_url) > 0 ->
        api_url

      _ ->
        External.Config.resolve(module(), :api_url, nil, "")
    end
  end

  @spec api_url(path :: String.t(), opts :: list()) :: String.t()
  def api_url(path, opts) do
    endpoint(opts) <> path
  end

  @spec http() :: module()
  def http() do
    External.Config.resolve(module(), :http, External.Paypal.Req, External.Paypal.Req)
  end

  defp module() do
    External.Meilisearch
  end
end
