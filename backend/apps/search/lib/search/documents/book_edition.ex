defmodule Search.Documents.BookEdition do
  @moduledoc """
  Search document for book editions
  """

  @spec encode(book_edition :: Horde.BookEdition.t()) :: map()
  def encode(%Horde.BookEdition{authors: authors} = book_edition) do
    %{
      asin: book_edition.asin,
      authors: Enum.map(authors, fn author -> author.name end),
      book_id: book_edition.book_id,
      cover: book_edition.cover,
      description: String.slice(book_edition, 0, 50),
      format: Atom.to_string(book_edition.format),
      id: book_edition.id,
      isbn: book_edition.isbn,
      title: book_edition.title,
      updated_at: DateTime.to_unix(book_edition.updated_at)
    }
  end

  @book_edition_attributes [
    "asin",
    "authors",
    "cover",
    "description",
    "format",
    "id",
    "isbn",
    "title",
    "updated_at"
  ]

  @spec selectable_attributes() :: list()
  def selectable_attributes(), do: @book_edition_attributes
end
