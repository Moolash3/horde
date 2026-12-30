defmodule Horde.BookGenreFactory do
  @moduledoc """
  ExMachina Factory for `Horde.BookGenre`
  """

  @doc """
  Used to insert `Horde.BookGenre`

  ## Examples

  ```elixir
  insert(:book_genre)
  ```
  """
  @spec book_genre_factory(
          attrs :: %{
            optional(atom()) => term()
          }
        ) :: Horde.BookGenre.t()
  def book_genre_factory(attrs) do
    %Horde.BookGenre{}
    |> Kernel.struct(defaults())
    |> ExMachina.merge_attributes(attrs)
    |> ExMachina.evaluate_lazy_attributes()
  end

  defp defaults() do
    %{}
    |> Map.put(:tag, "fantasy")
  end

  @doc """
  Used to insert `Horde.BookGenreJoin`

  ## Examples

  ```elixir
  insert(:book_genre_join)
  ```
  """
  @spec book_genre_join_factory(
          attrs :: %{
            optional(atom()) => term()
          }
        ) :: Horde.BookGenreJoin.t()
  def book_genre_join_factory(attrs) do
    %Horde.BookGenreJoin{}
    |> Kernel.struct(%{
      book: Horde.Factory.build(:book),
      book_genre: Horde.Factory.build(:book_genre)
    })
    |> ExMachina.merge_attributes(attrs)
    |> ExMachina.evaluate_lazy_attributes()
  end
end
