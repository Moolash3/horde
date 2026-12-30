defmodule External.Meilisearch.Finch do
  @moduledoc false

  require Logger

  @behaviour External.Meilisearch.Adapter

  @impl true
  def post(url, body, headers) do
    Logger.debug("POST: #{url}")

    :post
    |> Finch.build(url, headers, body)
    |> Finch.request(Finch.Meilisearch)
  end

  @impl true
  def patch(url, body, headers) do
    Logger.debug("PATCH: #{url}")

    :patch
    |> Finch.build(url, headers, body)
    |> Finch.request(Finch.Meilisearch)
  end

  @impl true
  def put(url, body, headers) do
    Logger.debug("PUT: #{url}")

    :put
    |> Finch.build(url, headers, body)
    |> Finch.request(Finch.Meilisearch)
  end

  @impl true
  def get(url, headers) do
    Logger.debug("GET: #{url}")

    :get
    |> Finch.build(url, headers)
    |> Finch.request(Finch.Meilisearch)
  end

  @impl true
  def delete(url, headers) do
    Logger.debug("DELETE: #{url}")

    :delete
    |> Finch.build(url, headers)
    |> Finch.request(Finch.Meilisearch)
  end
end
