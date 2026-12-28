defmodule Horde.BookFactory do
  @moduledoc """
  ExMachina Factory for `Horde.Book`
  """

  @doc """
  Used to insert `Horde.Book`

  ## Examples

  ```elixir
  insert(:book)
  ```
  """
  @spec book_factory(
          attrs :: %{
            optional(atom()) => term()
          }
        ) :: Horde.Factory.t()
  def book_factory(attrs) do
    %Horde.Book{}
    |> Kernel.struct(defaults())
    |> ExMachina.merge_attributes(attrs)
    |> ExMachina.evaluate_lazy_attributes()
  end

  defp defaults() do
    %{}
    |> Map.put(:title, Faker.Person.title())
    |> Map.put(:published_at, DateTime.utc_now())
    |> Map.put(:order, 1)
    |> Map.put(:hidden, false)
  end

  @spec with_book_edition(book :: Horde.Book.t(), book_edition_attrs :: map()) ::
          Horde.Book.t()
  def with_book_edition(book, book_edition_attrs \\ %{})

  def with_book_edition(
        %Horde.Book{} = book,
        book_edition_attrs
      ) do
    attrs = Map.put(book_edition_attrs, :book, book)

    Horde.Factory.insert(:book_edition, attrs)

    Horde.Repo.preload(book, :book_editions)
  end

  @spec with_book_genre(book :: Horde.Book.t(), book_genre_attrs :: map()) ::
          Horde.Book.t()
  def with_book_genre(book, book_genre_attrs \\ %{})

  def with_book_genre(
        %Horde.Book{} = book,
        book_genre_attrs
      ) do
    attrs = Map.put(book_genre_attrs, :book, book)

    Horde.Factory.insert(:book_genre_join, attrs)

    Horde.Repo.preload(book, :book_genres)
  end
end
