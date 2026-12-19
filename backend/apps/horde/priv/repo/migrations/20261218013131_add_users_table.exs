defmodule Horde.Repo.Migrations.AddUsersTable do
  use Ecto.Migration

  def up do
    execute("CREATE EXTENSION citext")

    create table(:users, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:email, :citext, null: false)
      add(:username, :string, null: false)
      add(:deleted_at, :utc_datetime_usec)

      timestamps(type: :utc_datetime_usec)
    end

    create(unique_index(:users, [:email]))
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

  def down do
    drop(index(:user_credentials, [:user_id]))
    drop(table(:user_credentials))

    drop(index(:users, [:email]))
    drop(index(:users, [:username]))
    drop(table(:users))

    execute("DROP EXTENSION citext")
  end
end
