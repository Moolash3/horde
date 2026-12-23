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

    has_many(:user_credentials, Horde.UserCredential)

    timestamps(type: :utc_datetime_usec)
  end

  @spec create_changeset(params :: map()) :: Ecto.Changeset.t()
  def create_changeset(params) do
    %__MODULE__{}
    |> Ecto.Changeset.cast(params, [:email, :username])
  end
end
