defmodule Search.Settings.BookEditions do
  @moduledoc """
  Settings and configuration for the book_editions index
  """

  @spec disable_facet_search() :: {:ok, map()} | {:error, term()}
  def disable_facet_search() do
    External.Meilisearch.put("/indexes/book_editions/settings/facet-search", "false")
  end

  @spec update_ranking_rules() :: {:ok, map()} | {:error, term()}
  def update_ranking_rules() do
    External.Meilisearch.Api.Settings.update_ranking_rules(
      Search.Indexes.index(:book_editions),
      [
        "exactness",
        "words",
        "proximity",
        "attribute",
        "typo",
        "sort",
        "updated_at:desc"
      ]
    )
  end

  @spec update_settings() :: {:ok, map()} | {:error, term()}
  def update_settings() do
    External.Meilisearch.Api.Settings.update_settings(
      Search.Indexes.index(:book_editions),
      %{
        filterableAttributes: [
          "asin",
          "book_id",
          "format",
          "isbn",
          "updated_at"
        ],
        sortableAttributes: [
          "format",
          "updated_at"
        ]
      }
    )
  end

  @spec update_searchable_attributes() :: {:ok, map()} | {:error, term()}
  def update_searchable_attributes() do
    External.Meilisearch.Api.Settings.update_searchable_attributes(
      Search.Indexes.index(:book_editions),
      [
        "title",
        "authors"
      ]
    )
  end
end
