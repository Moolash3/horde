defmodule Horde.Repo.Migrations.AddUsersTable do
  use Ecto.Migration

  def change do
    create table(:users, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:username, :string)
      add(:claimed, :boolean)
      add(:claimed_at, :utc_datetime_usec)
      add(:deleted_at, :utc_datetime_usec)

      timestamps(type: :utc_datetime_usec)
    end

    create(index(:users, [:username], unique: true))
  end
end
