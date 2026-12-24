defmodule Horde.BookEditionAuthorJoin do
  @moduledoc """
  Horde book edition author join
  """

  @type t() :: %__MODULE__{
          id: String.t(),
          book_edition: Horde.BookEdition.t(),
          author: Horde.Author.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  use Ecto.Schema

  @primary_key {:id, Uniq.UUID, autogenerate: true, version: 7}
  @foreign_key_type :binary_id
  schema "book_edition_author_joins" do
    belongs_to(:book_edition, Horde.BookEdition)
    belongs_to(:author, Horde.Author)

    timestamps(type: :utc_datetime_usec)
  end

  @spec create_changeset(
          params :: %{
            required(:book_edition_id) => String.t(),
            required(:author_id) => String.t()
          }
        ) :: Ecto.Changeset.t()
  def create_changeset(params) do
    %__MODULE__{}
    |> Ecto.Changeset.cast(params, [
      :book_edition_id,
      :author_id
    ])
    |> Ecto.Changeset.validate_required([:book_edition_id, :author_id])
  end
end
