defmodule Horde.BookGenreJoin do
  @moduledoc """
  Horde book genre join
  """

  @type t() :: %__MODULE__{
          id: String.t(),
          book: Horde.BookSeries.t(),
          book_genre: Horde.BookGenre.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  use Ecto.Schema

  @primary_key {:id, Uniq.UUID, autogenerate: true, version: 7}
  @foreign_key_type :binary_id
  schema "book_genre_joins" do
    belongs_to(:book, Horde.Book)
    belongs_to(:book_genre, Horde.BookGenre)

    timestamps(type: :utc_datetime_usec)
  end

  @spec create_changeset(
          params :: %{
            required(:book_id) => String.t(),
            required(:book_genre_id) => String.t()
          }
        ) :: Ecto.Changeset.t()
  def create_changeset(params) do
    %__MODULE__{}
    |> Ecto.Changeset.cast(params, [
      :book_id,
      :book_genre_id
    ])
    |> Ecto.Changeset.validate_required([:book_id, :book_genre_id])
  end
end
