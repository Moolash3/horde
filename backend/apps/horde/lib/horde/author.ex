defmodule Horde.Author do
  @moduledoc """
  Horde author
  """

  @type author_type() :: :writer | :illustrator
  @type t() :: %__MODULE__{
          id: String.t(),
          name: String.t(),
          bio: String.t() | nil,
          avatar: String.t() | nil,
          type: author_type(),
          book_edition_author_joins:
            Ecto.Association.NotLoaded.t() | list(Horde.BookEditionAuthorJoin.t()),
          book_editions: Ecto.Association.NotLoaded.t() | list(Horde.BookEdition.t()),
          book_series_author_joins:
            Ecto.Association.NotLoaded.t() | list(Horde.BookSeriesAuthorJoins.t()),
          book_series: Ecto.Association.NotLoaded.t() | list(Horde.BookSeries.t()),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  use Ecto.Schema

  @primary_key {:id, Uniq.UUID, autogenerate: true, version: 7}
  @foreign_key_type :binary_id
  schema "authors" do
    field(:name, :string)
    field(:bio, :string)
    field(:avatar, :string)

    field(:type, Ecto.Enum,
      values: [
        writer: 1,
        illustrator: 2
      ]
    )

    has_many(:book_edition_author_joins, Horde.BookEditionAuthorJoin)
    has_many(:book_editions, through: [:book_edition_author_joins, :book_edition])

    has_many(:book_series_author_joins, Horde.BookSeriesAuthorJoin)
    has_many(:book_series, through: [:book_series_author_joins, :book_series])

    timestamps(type: :utc_datetime_usec)
  end

  @spec create_changeset(
          params :: %{
            required(:name) => String.t(),
            required(:type) => author_type(),
            optional(:bio) => String.t(),
            optional(:avatar) => term()
          }
        ) :: Ecto.Changeset.t()
  def create_changeset(params) do
    %__MODULE__{}
    |> Ecto.Changeset.cast(params, [:name, :bio, :type])
    |> Ecto.Changeset.validate_required([:name, :type])
    |> Ecto.Changeset.validate_length(:bio, max: 1_200)
  end
end
