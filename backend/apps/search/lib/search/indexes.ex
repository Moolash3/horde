defmodule Search.Indexes do
  @moduledoc """
  Meilisearch indexes
  """

  @type index() :: :book_editions

  @spec init() :: :ok
  def init() do
    indexes()
    |> Enum.each(fn index ->
      External.Meilisearch.Api.Indexes.create(index, primary_key: "id")
    end)
  end

  @spec update_settings() :: :ok
  def update_settings() do
    indexes()
    |> Enum.each(fn index ->
      Search.Settings.update_ranking_rules(index)
      Search.Settings.update_settings(index)
      Search.Settings.update_searchable_attributes(index)
    end)
  end

  @spec index(index :: index()) :: String.t()
  def index(index), do: Search.index_with_prefix(index)

  defp indexes() do
    [
      index(:book_editions)
    ]
  end
end
