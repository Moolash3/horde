defmodule Horde.BookGenre do
  @moduledoc """
  Horde book genre
  """

  @type t() :: %__MODULE__{
          id: String.t(),
          tag: String.t(),
          book_genre_joins: Ecto.Association.NotLoaded.t() | list(Horde.BookGenreJoin.t()),
          books: Ecto.Association.NotLoaded.t() | list(Horde.Book.t()),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  use Ecto.Schema

  @primary_key {:id, Uniq.UUID, autogenerate: true, version: 7}
  @foreign_key_type :binary_id
  schema "book_genres" do
    field(:tag, :string)

    has_many(:book_genre_joins, Horde.BookGenreJoin)
    has_many(:books, through: [:book_genre_joins, :book])

    timestamps(type: :utc_datetime_usec)
  end

  @spec create_changeset(
          params :: %{
            required(:tag) => String.t()
          }
        ) :: Ecto.Changeset.t()
  def create_changeset(params) do
    %__MODULE__{}
    |> Ecto.Changeset.cast(params, [
      :title
    ])
    |> Ecto.Changeset.validate_required([:tag])
    |> Ecto.Changeset.validate_length(:tag, min: 3, max: 255)
  end
end
