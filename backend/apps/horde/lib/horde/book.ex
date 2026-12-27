defmodule Horde.Book do
  @moduledoc """
  Horde book
  """

  @type t() :: %__MODULE__{
          id: String.t(),
          title: String.t(),
          published_at: DateTime.t() | nil,
          order: Decimal.t(),
          hidden: boolean(),
          book_genre_joins: Ecto.Association.NotLoaded.t() | list(Horde.BookGenreJoin.t()),
          book_genres: Ecto.Association.NotLoaded.t() | list(Horde.BookGenre.t()),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  use Ecto.Schema

  @primary_key {:id, Uniq.UUID, autogenerate: true, version: 7}
  @foreign_key_type :binary_id
  schema "books" do
    field(:title, :string)
    field(:published_at, :utc_datetime_usec)
    field(:order, :decimal)
    field(:hidden, :boolean, default: false)

    belongs_to(:book_series, Horde.BookSeries)

    has_many(:book_genre_joins, Horde.BookGenreJoin)
    has_many(:book_genres, through: [:book_genre_joins, :book_genre])

    has_many(:book_editions, Horde.BookEdition)
    has_many(:public_book_editions, Horde.BookEdition, where: [hidden: false])

    timestamps(type: :utc_datetime_usec)
  end

  @spec create_changeset(
          params :: %{
            required(:title) => String.t(),
            required(:order) => Decimal.t(),
            required(:hidden) => boolean(),
            optional(:published_at) => DateTime.t(),
            optional(:book_series_id) => String.t()
          }
        ) :: Ecto.Changeset.t()
  def create_changeset(params) do
    %__MODULE__{}
    |> Ecto.Changeset.cast(params, [
      :title,
      :published_at,
      :order,
      :hidden
    ])
    |> Ecto.Changeset.validate_required([
      :title,
      :hidden,
      :order,
      :book_series_id
    ])
  end
end
