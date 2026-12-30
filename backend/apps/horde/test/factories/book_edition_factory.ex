defmodule Horde.BookEditionFactory do
  @moduledoc """
  ExMachina Factory for `Horde.BookEdition`
  """

  @doc """
  Used to insert `Horde.BookEdition`

  ## Examples

  ```elixir
  insert(:book_edition)
  ```
  """
  @spec book_edition_factory(
          attrs :: %{
            optional(atom()) => term()
          }
        ) :: Horde.BookEdition.t()
  def book_edition_factory(attrs) do
    %Horde.BookEdition{}
    |> Kernel.struct(defaults())
    |> ExMachina.merge_attributes(attrs)
    |> ExMachina.evaluate_lazy_attributes()
  end

  defp defaults() do
    %{}
    |> Map.put(:book, Horde.Factory.build(:book))
    |> Map.put(:title, Faker.Person.title())
    |> Map.put(:description, Faker.Markdown.markdown())
    |> Map.put(:page_count, Enum.random(10..1_000))
    |> Map.put(:published_at, DateTime.utc_now())
    |> Map.put(:published_by, Faker.Person.title())
    |> Map.put(:isbn, Faker.Code.isbn13())
    |> Map.put(:asin, "0356514293")
    |> Map.put(:language, "English")
    |> Map.put(:featured, true)
    |> Map.put(:hidden, false)
    |> Map.put(:format, :physical)
  end
end
