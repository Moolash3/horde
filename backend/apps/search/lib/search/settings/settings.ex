defmodule Search.Settings do
  @moduledoc """
  Meilisearch index settings
  """

  @spec update_ranking_rules(index :: Search.Indexes.index()) :: term()
  def update_ranking_rules(:book_editions),
    do: Search.Settings.BookEditions.update_ranking_rules()

  @spec update_settings(index :: Search.Indexes.index()) :: term()
  def update_settings(:book_editions), do: Search.Settings.BookEditions.update_settings()

  @spec update_searchable_attributes(index :: Search.Indexes.index()) :: term()
  def update_searchable_attributes(:book_editions),
    do: Search.Settings.BookEditions.update_searchable_attributes()
end
