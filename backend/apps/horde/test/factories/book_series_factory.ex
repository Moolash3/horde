defmodule Horde.BookSeriesFactory do
  @moduledoc """
  ExMachina Factory for `Horde.BookSeries`
  """

  @doc """
  Used to insert `Horde.BookSeries`

  ## Examples

  ```elixir
  insert(:book_series)
  ```
  """
  @spec book_series_factory(
          attrs :: %{
            optional(atom()) => term()
          }
        ) :: Horde.BookSeries.t()
  def book_series_factory(attrs) do
    %Horde.BookSeries{}
    |> Kernel.struct(defaults())
    |> ExMachina.merge_attributes(attrs)
    |> ExMachina.evaluate_lazy_attributes()
  end

  defp defaults() do
    %{}
    |> Map.put(:title, Faker.Person.title())
  end

  @spec with_book(book_series :: Horde.BookSeries.t(), book_attrs :: map()) ::
          Horde.BookSeries.t()
  def with_book(book_series, book_attrs \\ %{})

  def with_book(
        %Horde.BookSeries{} = book_series,
        book_series_attrs
      ) do
    attrs = Map.put(book_series_attrs, :book_series, book_series)

    Horde.Factory.insert(:book, attrs)

    Horde.Repo.preload(book_series, :book_series)
  end
end
