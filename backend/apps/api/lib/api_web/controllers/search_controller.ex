defmodule ApiWeb.SearchController do
  @moduledoc """
  Proxy for meilisearch queries
  """

  use ApiWeb, :controller

  @private_indexes []

  @spec search(conn :: Plug.Conn.t(), params :: term()) :: Plug.Conn.t()
  def search(conn, nil), do: json(conn, build_empty_return(%{}))
  def search(conn, params) when map_size(params) == 0, do: json(conn, build_empty_return(%{}))

  def search(conn, params) do
    with indexes <- get_indexes(params),
         :ok <- maybe_ensure_authenticated(conn, indexes),
         {:ok, queries} <- build_params(params),
         params <- Map.put(%{}, "queries", Enum.reverse(queries)),
         {:ok, response} <- External.Meilisearch.Api.Search.multi_search(params) do
      json(conn, clamp_response_totals(response))
    else
      _ ->
        json(conn, build_empty_return(params))
    end
  end

  defp get_indexes(params) do
    params
    |> Util.Map.get(:queries, [])
    |> Enum.reduce([], fn query, acc ->
      query
      |> Util.Map.get(:indexUid, "")
      |> String.split(":")
      |> List.first()
      |> then(&[&1 | acc])
    end)
  end

  defp maybe_ensure_authenticated(%Plug.Conn{} = conn, indexes) do
    indexes
    |> Enum.any?(fn index -> index in @private_indexes end)
    |> case do
      true -> ensure_authenticated(conn)
      false -> :ok
    end
  end

  defp ensure_authenticated(%Plug.Conn{
         private: %{
           authorization_context: %Api.Authorization.Context{user: %Horde.User{deleted_at: nil}}
         }
       }),
       do: :ok

  defp ensure_authenticated(_conn), do: {:error, 401}

  defp build_params(query) do
    query
    |> Util.Map.get(:queries, [])
    |> Enum.reduce_while([], fn query, acc ->
      index =
        query
        |> Util.Map.get(:indexUid, "")
        |> String.split(":")
        |> List.first()

      with :ok <- validate_query(query),
           [_ | _] <-
             query
             |> Util.Map.get(:indexUid, "")
             |> get_attributes() do
        {:cont,
         [
           query
           |> maybe_add_filters(index)
           |> add_attributes_to_retrieve()
           | acc
         ]}
      else
        _ ->
          {:halt, {:error, 404}}
      end
    end)
    |> case do
      {:error, error} -> {:error, error}
      params -> {:ok, params}
    end
  end

  defp validate_query(%{"hitsPerPage" => hits_per_page}) when hits_per_page <= 100, do: :ok
  defp validate_query(%{hitsPerPage: hits_per_page}) when hits_per_page <= 100, do: :ok
  defp validate_query(_query), do: :error

  defp maybe_add_filters(query, _index) do
    query
  end

  defp add_attributes_to_retrieve(query) do
    query
    |> Util.Map.get(:indexUid, "")
    |> get_attributes()
    |> then(&Map.put(query, "attributesToRetrieve", &1))
  end

  defp get_attributes("book_editions" <> _) do
    Search.Documents.BookEdition.selectable_attributes()
  end

  defp get_attributes(_index), do: []

  # Meilisearch v1.46+ returns uncapped totals past pagination.maxTotalHits
  # (meilisearch/meilisearch#6482, #6702), advertising pages that return no hits.
  defp clamp_response_totals(%{"results" => results} = response) do
    Map.put(response, "results", Enum.map(results, &clamp_totals/1))
  end

  defp clamp_response_totals(response), do: response

  defp clamp_totals(%{"totalHits" => total_hits, "hitsPerPage" => hits_per_page} = result) do
    clamped_hits = min(total_hits, max_total_hits())

    result
    |> Map.put("totalHits", clamped_hits)
    |> Map.put("totalPages", total_pages(clamped_hits, hits_per_page))
  end

  defp clamp_totals(%{"estimatedTotalHits" => estimated_total_hits} = result) do
    Map.put(result, "estimatedTotalHits", min(estimated_total_hits, max_total_hits()))
  end

  defp clamp_totals(result), do: result

  defp total_pages(_hits, 0), do: 0
  defp total_pages(hits, hits_per_page), do: ceil(hits / hits_per_page)

  defp max_total_hits(), do: 1000

  defp build_empty_return(params) do
    params
    |> Util.Map.get(:queries, [])
    |> Enum.map(fn query ->
      query
      |> Map.put("hits", [])
      |> Map.put("query", "")
      |> Map.put("processingTimeMs", 0)
      |> Map.put("totalPages", 0)
      |> Map.put("totalHits", 0)
    end)
    |> then(&Map.put(%{}, :results, &1))
  end
end
