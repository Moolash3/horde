defmodule External.Meilisearch.Api.Settings do
  @moduledoc """
  Functions to interact with Meilisearch settings
  """

  alias External.Meilisearch

  @doc """
  Updates searchable attributes for an index
  https://docs.meilisearch.com/reference/api/settings.html#update-settings
  """
  @spec update_searchable_attributes(
          uid :: String.t(),
          searchable_attributes :: map() | list(),
          opts :: list()
        ) :: External.Response.response()
  def update_searchable_attributes(uid, searchable_attributes, opts \\ []) do
    "/indexes/#{uid}/settings/searchable-attributes"
    |> Meilisearch.put(searchable_attributes, [], opts)
  end

  @doc """
  Updates ranking rules for an index
  https://docs.meilisearch.com/reference/api/settings.html#update-settings
  """
  @spec update_ranking_rules(uid :: String.t(), ranking_rules :: list() | map(), opts :: list()) ::
          External.Response.response()
  def update_ranking_rules(uid, ranking_rules, opts \\ []) do
    "/indexes/#{uid}/settings/ranking-rules"
    |> Meilisearch.put(ranking_rules, [], opts)
  end

  @doc """
  Updates settings for an index
  https://docs.meilisearch.com/reference/api/settings.html#update-settings
  """
  @spec update_settings(uid :: String.t(), settings :: map(), opts :: list()) ::
          External.Response.response()
  def update_settings(uid, settings, opts \\ []) do
    "/indexes/#{uid}/settings"
    |> Meilisearch.patch(settings, [], opts)
  end

  @doc """
  Updates synonyms for an index
  https://docs.meilisearch.com/reference/api/settings.html#synonyms
  """
  @spec update_synonyms(uid :: String.t(), synonyms :: map()) :: External.Response.response()
  def update_synonyms(uid, synonyms) do
    "/indexes/#{uid}/settings/synonyms"
    |> Meilisearch.put(synonyms)
  end

  @doc """
  Updates synonyms for an index
  https://docs.meilisearch.com/reference/api/settings.html#typo-tolerance
  """
  @spec typo_tolerance(uid :: String.t(), tolerance :: map()) :: External.Response.response()
  def typo_tolerance(uid, tolerance) do
    "/indexes/#{uid}/settings/typo-tolerance"
    |> Meilisearch.patch(tolerance)
  end
end
