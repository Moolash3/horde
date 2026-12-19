defmodule Horde.User do
  @moduledoc """
  Voltix user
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

    timestamps(type: :utc_datetime_usec)
  end
end
