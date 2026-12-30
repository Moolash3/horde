defmodule External.Meilisearch do
  @moduledoc false

  @doc """
  Makes a GET request to the configured API
  """
  @spec get(String.t(), External.Response.headers()) :: External.Response.response()
  def get(path, headers \\ [], opts \\ []) do
    path
    |> External.Meilisearch.Config.api_url(opts)
    |> External.Meilisearch.Config.http().get(merge_default_headers(headers, opts))
    |> External.Response.parse("meilisearch_api")
  end

  @doc """
  Makes a POST request to the configured API
  """
  @spec post(
          String.t(),
          String.t() | map() | list(),
          External.Response.headers(),
          opts :: keyword()
        ) :: External.Response.response()
  def post(path, body \\ "", headers \\ [], opts \\ [])

  def post(path, body, headers, opts) when is_map(body) do
    post(path, JSON.encode!(body), headers, opts)
  end

  def post(path, body, headers, opts) when is_list(body) do
    post(path, JSON.encode!(body), headers, opts)
  end

  def post(path, body, headers, opts) do
    path
    |> External.Meilisearch.Config.api_url(opts)
    |> External.Meilisearch.Config.http().post(
      body,
      merge_default_headers(headers, opts)
    )
    |> External.Response.parse("meilisearch_api")
  end

  @doc """
  Makes a PATCH request to the configured API
  """
  @spec patch(
          String.t(),
          String.t() | map() | list(),
          External.Response.headers(),
          opts :: keyword()
        ) :: External.Response.response()
  def patch(path, body \\ "", headers \\ [], opts \\ [])

  def patch(path, body, headers, opts) when is_map(body) do
    patch(path, JSON.encode!(body), headers, opts)
  end

  def patch(path, body, headers, opts) when is_list(body) do
    patch(path, JSON.encode!(body), headers, opts)
  end

  def patch(path, body, headers, opts) do
    path
    |> External.Meilisearch.Config.api_url(opts)
    |> External.Meilisearch.Config.http().patch(
      body,
      merge_default_headers(headers, opts)
    )
    |> External.Response.parse("meilisearch_api")
  end

  @doc """
  Makes a PUT request to the configured API
  """
  @spec put(String.t(), String.t() | map() | list(), External.Response.headers()) ::
          External.Response.response()
  def put(path, body \\ "", headers \\ [], opts \\ [])

  def put(path, body, headers, opts) when is_map(body) do
    put(path, JSON.encode!(body), headers, opts)
  end

  def put(path, body, headers, opts) when is_list(body) do
    put(path, JSON.encode!(body), headers, opts)
  end

  def put(path, body, headers, opts) do
    path
    |> External.Meilisearch.Config.api_url(opts)
    |> External.Meilisearch.Config.http().put(
      body,
      merge_default_headers(headers, opts)
    )
    |> External.Response.parse("meilisearch_api")
  end

  @doc """
  Makes a DELETE request to the configured API
  """
  @spec delete(String.t(), External.Response.headers()) :: External.Response.response()
  def delete(path, headers \\ [], opts \\ [])

  def delete(path, headers, opts) do
    path
    |> External.Meilisearch.Config.api_url(opts)
    |> External.Meilisearch.Config.http().delete(merge_default_headers(headers, opts))
    |> External.Response.parse("meilisearch_api")
  end

  @doc """
  Default headers to be used when making a Giving Block API request.
  """
  @spec merge_default_headers(headers :: External.Response.headers(), opts :: keyword()) ::
          External.Response.headers()
  def merge_default_headers(headers, opts \\ []) do
    merge(
      [
        {"Content-Type", "application/json"},
        {"Authorization", "Bearer #{External.Meilisearch.Config.api_key(opts)}"}
      ],
      headers
    )
  end

  @spec search_headers() :: External.Response.headers()
  def search_headers() do
    [{"Authorization", "Bearer #{External.Meilisearch.Config.search_key()}"}]
  end

  defp merge(defaults, provided) do
    defaults
    |> Map.new()
    |> Map.merge(Map.new(provided))
    |> Map.to_list()
  end
end
