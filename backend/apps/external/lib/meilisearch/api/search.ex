defmodule External.Meilisearch.Api.Search do
  @moduledoc """
  Functions to interact with Meilisearch search
  """

  @doc """
  Searches the API
  https://docs.meilisearch.com/reference/api/search.html#search-in-an-index-with-post-route
  """
  @spec search(uid :: String.t(), search_query :: String.t() | map(), opts :: list()) :: term()
  def search(uid, search_query, _opts \\ []) do
    "/indexes/#{uid}/search"
    |> External.Meilisearch.post(search_query)
  end

  @doc """
  Searches the multi search API
  https://www.meilisearch.com/docs/reference/api/multi-search/perform-a-multi-search
  """
  @spec multi_search(search_query :: String.t() | map()) :: term()
  def multi_search(search_query) do
    "/multi-search"
    |> External.Meilisearch.post(search_query, External.Meilisearch.search_headers())
  end
end
