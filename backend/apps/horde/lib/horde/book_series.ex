defmodule Horde.BookSeries do
  @moduledoc """
  Horde book series
  """

  @type t() :: %__MODULE__{
          id: String.t(),
          title: String.t(),
          books: Ecto.Association.NotLoaded.t() | list(Horde.Book.t()),
          book_series_author_joins:
            Ecto.Association.NotLoaded.t() | list(Horde.BookSeriesAuthorJoin.t()),
          authors: Ecto.Association.NotLoaded.t() | list(Horde.Author.t()),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  use Ecto.Schema

  @primary_key {:id, Uniq.UUID, autogenerate: true, version: 7}
  @foreign_key_type :binary_id
  schema "book_series" do
    field(:title, :string)

    has_many(:all_books, Horde.Book)
    has_many(:books, Horde.Book, where: [hidden: false])

    has_many(:book_series_author_joins, Horde.BookSeriesAuthorJoin)
    has_many(:authors, through: [:book_series_author_joins, :author])

    timestamps(type: :utc_datetime_usec)
  end

  @spec create_changeset(
          params :: %{
            required(:title) => String.t()
          }
        ) :: Ecto.Changeset.t()
  def create_changeset(params) do
    %__MODULE__{}
    |> Ecto.Changeset.cast(params, [
      :title
    ])
    |> Ecto.Changeset.validate_required([:title])
    |> Ecto.Changeset.validate_length(:title, min: 3, max: 255)
  end
end
