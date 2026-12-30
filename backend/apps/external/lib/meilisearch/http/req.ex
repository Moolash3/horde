defmodule External.Meilisearch.Req do
  @moduledoc false

  require Logger

  @behaviour External.Meilisearch.Adapter

  @impl true
  def post(url, body, headers) do
    Logger.debug("POST: #{url}")

    Req.post(
      url,
      body: body,
      headers: Map.new(headers),
      finch: [name: Finch.Meilisearch]
    )
  end

  @impl true
  def patch(url, body, headers) do
    Logger.debug("PATCH: #{url}")

    Req.patch(
      url,
      body: body,
      headers: Map.new(headers),
      finch: [name: Finch.Meilisearch]
    )
  end

  @impl true
  def put(url, body, headers) do
    Logger.debug("PUT: #{url}")

    Req.put(
      url,
      body: body,
      headers: Map.new(headers),
      finch: [name: Finch.Meilisearch]
    )
  end

  @impl true
  def get(url, headers) do
    Logger.debug("GET: #{url}")

    Req.get(
      url,
      headers: Map.new(headers),
      finch: [name: Finch.Meilisearch]
    )
  end

  @impl true
  def delete(url, headers) do
    Logger.debug("DELETE: #{url}")

    Req.delete(
      url,
      headers: Map.new(headers),
      finch: [name: Finch.Meilisearch]
    )
  end
end
