defmodule Horde.Repo.Migrations.AddUsersTable do
  use Ecto.Migration

  def change do
    create table(:users, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:username, :string)
      add(:deleted_at, :utc_datetime_usec)

      timestamps(type: :utc_datetime_usec)
    end

    create(unique_index(:users, [:username]))

    create table(:user_credentials, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:user_id, references(:users, type: :uuid))
      add(:key_id, :text)
      add(:cose_key, :text)
      add(:aaguid, :text)

      timestamps(type: :utc_datetime_usec)
    end

    create(index(:user_credentials, [:user_id]))
  end
end
