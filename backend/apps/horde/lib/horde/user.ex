defmodule Horde.User do
  @moduledoc """
  Horde user
  """

  @type t() :: %__MODULE__{
          id: String.t(),
          email: String.t(),
          username: String.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  use Ecto.Schema

  @primary_key {:id, Uniq.UUID, autogenerate: true, version: 7}
  @foreign_key_type :binary_id
  schema "users" do
    field(:email, :string, redact: true)
    field(:username, :string)
    field(:deleted_at, :utc_datetime_usec)

    has_many(:user_credentials, Horde.UserCredential)

    timestamps(type: :utc_datetime_usec)
  end

  @spec create_changeset(
          params :: %{
            required(:email) => String.t(),
            required(:username) => String.t()
          }
        ) :: Ecto.Changeset.t()
  def create_changeset(params) do
    %__MODULE__{}
    |> Ecto.Changeset.cast(params, [:email, :username])
    |> Ecto.Changeset.validate_required([:email, :username])
    |> Ecto.Changeset.validate_length(:email, max: 255)
    |> Ecto.Changeset.validate_length(:username, max: 255)
  end
end
