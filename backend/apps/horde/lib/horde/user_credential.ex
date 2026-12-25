defmodule Horde.UserCredential do
  @moduledoc """
  Horde user credential

  Used for passkey authentication
  """

  @type t() :: %__MODULE__{
          id: String.t(),
          key_id: String.t(),
          cose_key: String.t(),
          aaguid: String.t(),
          inserted_at: DateTime.t(),
          updated_at: DateTime.t()
        }

  use Ecto.Schema

  @primary_key {:id, Uniq.UUID, autogenerate: true, version: 7}
  @foreign_key_type :binary_id
  schema "user_credentials" do
    field(:key_id, :string, redact: true)
    field(:cose_key, Horde.Ecto.EncryptedBinary, redact: true)
    field(:aaguid, Horde.Ecto.EncryptedBinary, redact: true)

    belongs_to(:user, Horde.User)

    timestamps(type: :utc_datetime_usec)
  end

  @spec create_changeset(
          params :: %{
            required(:user_id) => String.t(),
            required(:key_id) => String.t(),
            required(:cose_key) => String.t(),
            optional(:aaguid) => String.t()
          }
        ) :: Ecto.Changeset.t()
  def create_changeset(params) when is_map(params) do
    %__MODULE__{}
    |> Ecto.Changeset.cast(params, [:user_id, :key_id, :cose_key, :aaguid])
    |> Ecto.Changeset.validate_required([:user_id, :key_id, :cose_key])
  end

  @spec register_new_cose_key(
          user :: Horde.User.t(),
          raw_id_b64 :: String.t(),
          cose_key :: String.t(),
          maybe_aaguid :: term()
        ) :: {:ok, t()} | {:error, term()}
  def register_new_cose_key(user, raw_id_b64, cose_key, maybe_aaguid) do
    %{user_id: user.id, key_id: raw_id_b64, cose_key: cose_key, aaguid: maybe_aaguid}
    |> create_changeset()
    |> Horde.Repo.insert()
  end
end
