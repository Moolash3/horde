defmodule Horde.AuthorFactory do
  @moduledoc """
  ExMachina Factory for `Horde.Author`
  """

  @doc """
  Used to insert `Horde.Author`

  ## Examples

  ```elixir
  insert(:author)
  ```
  """
  @spec author_factory(
          attrs :: %{
            optional(atom()) => term()
          }
        ) :: Horde.Author.t()
  def author_factory(attrs) do
    %Horde.Author{}
    |> Kernel.struct(defaults())
    |> ExMachina.merge_attributes(attrs)
    |> ExMachina.evaluate_lazy_attributes()
  end

  defp defaults() do
    %{}
    |> Map.put(:name, Faker.Person.name())
    |> Map.put(:bio, Faker.Markdown.markdown())
    |> Map.put(:type, :writer)
  end

  @doc """
  Used to insert `Horde.BookSeriesAuthorJoin`

  ## Examples

  ```elixir
  insert(:book_series_author_join)
  ```
  """
  @spec book_series_author_join_factory(
          attrs :: %{
            optional(atom()) => term()
          }
        ) :: Horde.BookSeriesAuthorJoin.t()
  def book_series_author_join_factory(attrs) do
    %Horde.BookSeriesAuthorJoin{}
    |> Kernel.struct(%{
      book_series: Horde.Factory.build(:book_series),
      author: Horde.Factory.build(:author)
    })
    |> ExMachina.merge_attributes(attrs)
    |> ExMachina.evaluate_lazy_attributes()
  end

  @doc """
  Used to insert `Horde.BookEditionAuthorJoin`

  ## Examples

  ```elixir
  insert(:book_edition_author_join)
  ```
  """
  @spec book_edition_author_join_factory(
          attrs :: %{
            optional(atom()) => term()
          }
        ) :: Horde.BookEditionAuthorJoin.t()
  def book_edition_author_join_factory(attrs) do
    %Horde.BookEditionAuthorJoin{}
    |> Kernel.struct(%{
      book_edition: Horde.Factory.build(:book_edition),
      author: Horde.Factory.build(:author)
    })
    |> ExMachina.merge_attributes(attrs)
    |> ExMachina.evaluate_lazy_attributes()
  end

  @spec with_author_join(
          struct :: Horde.BookEdition.t() | Horde.BookSeries.t(),
          join_attrs :: map()
        ) ::
          Horde.BookEdition.t() | Horde.BookSeries.t()
  def with_author_join(struct, join_attrs \\ %{})

  def with_author_join(
        %Horde.BookEdition{} = book_edition,
        join_attrs
      ) do
    attrs = Map.put(join_attrs, :book_edition, book_edition)

    Horde.Factory.insert(:book_edition_author_join, attrs)

    Horde.Repo.preload(book_edition, :authors)
  end

  def with_author_join(
        %Horde.BookSeries{} = book_series,
        join_attrs
      ) do
    attrs = Map.put(join_attrs, :book_series, book_series)

    Horde.Factory.insert(:book_series_author_join, attrs)

    Horde.Repo.preload(book_series, :authors)
  end
end
