defmodule Horde.BookEdition do
  @moduledoc """
  Horde book edition
  """

  @type book_edition_format() :: :physical | :digital | :audio | :kindle
  @type t() :: %__MODULE__{
          id: String.t(),
          title: String.t(),
          description: String.t() | nil,
          page_count: Decimal.t() | nil,
          published_at: DateTime.t() | nil,
          published_by: String.t() | nil,
          isbn: String.t(),
          asin: String.t() | nil,
          language: String.t(),
          cover: String.t() | nil,
          featured: boolean(),
          hidden: boolean(),
          book: Ecto.Association.NotLoaded.t() | Horde.Book.t(),
          book_edition_author_joins:
            Ecto.Association.NotLoaded.t() | list(Horde.BookEditionAuthorJoin.t()),
          authors: Ecto.Association.NotLoaded.t() | list(Horde.Author.t()),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  use Ecto.Schema

  @primary_key {:id, Uniq.UUID, autogenerate: true, version: 7}
  @foreign_key_type :binary_id
  schema "book_editions" do
    field(:title, :string)
    field(:description, :string)
    field(:page_count, :decimal)
    field(:published_at, :utc_datetime_usec)
    field(:published_by, :string)
    field(:isbn, :string)
    field(:asin, :string)
    field(:language, :string)
    field(:cover, :string)
    field(:featured, :boolean, default: false)
    field(:hidden, :boolean, default: false)

    field(:format, Ecto.Enum,
      values: [
        physical: 1,
        digital: 2,
        audio: 3,
        kindle: 4
      ]
    )

    belongs_to(:book, Horde.Book)

    has_many(:book_edition_author_joins, Horde.BookEditionAuthorJoin)
    has_many(:authors, through: [:book_edition_author_joins, :author])

    timestamps(type: :utc_datetime_usec)
  end

  @spec create_changeset(
          params :: %{
            required(:book_id) => String.t(),
            required(:title) => String.t(),
            required(:format) => String.t(),
            required(:isbn) => String.t(),
            required(:language) => String.t(),
            optional(:description) => String.t(),
            optional(:page_count) => Decimal.t(),
            optional(:published_at) => DateTime.t(),
            optional(:published_by) => String.t(),
            optional(:cover) => term(),
            optional(:featured) => boolean(),
            optional(:hidden) => boolean()
          }
        ) :: Ecto.Changeset.t()
  def create_changeset(params) do
    %__MODULE__{}
    |> Ecto.Changeset.cast(params, [
      :book_id,
      :title,
      :description,
      :format,
      :page_count,
      :published_at,
      :published_by,
      :isbn,
      :asin,
      :language,
      :cover,
      :featured,
      :hidden
    ])
    |> Ecto.Changeset.validate_required([
      :book_id,
      :title,
      :format,
      :isbn,
      :language
    ])
    |> Ecto.Changeset.validate_length(:description, max: 1_200)
  end
end
