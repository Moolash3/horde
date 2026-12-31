defmodule Search.Documents.BookEdition do
  @moduledoc """
  Search document for books 
  """

  @spec encode(book_edition :: Horde.BookEdition.t()) :: map()
  def encode(%Horde.BookEdition{} = book_edition) do
    %{
      asin: book_edition.asin,
      authors: [],
      description: String.slice(book_edition, 0, 50),
      featured: book_edition.featured,
      id: book_edition.id,
      isbn: book_edition.isbn,
      title: book_edition.title,
      updated_at: DateTime.to_unix(book_edition.updated_at)
    }
  end

  @fact_attributes [
    "amount_raised",
    "description",
    "fact_ids",
    "facts",
    "id",
    "owner",
    "name",
    "status",
    "team",
    "total_amount_raised",
    "usage_type",
    "user"
  ]

  @spec selectable_attributes() :: list()
  def selectable_attributes(), do: @fact_attributes

  @spec selectable_attributes(has_permission :: :ok | {:error, String.t()}) :: list()
  def selectable_attributes(_has_permission), do: @fact_attributes
end
