defmodule Horde.Repo.Migrations.AddBooksTable do
  use Ecto.Migration

  def change do
    create table(:authors, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:name, :string, null: false)
      add(:bio, :text, null: true)
      add(:avatar, :string, null: true)
      add(:type, :integer, null: false, default: 1)

      timestamps(type: :utc_datetime_usec)
    end

    create table(:book_genres, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:tag, :string, null: false)

      timestamps(type: :utc_datetime_usec)
    end

    create(index(:book_genres, [:tag]))

    create table(:book_series, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:title, :string, null: false)

      timestamps(type: :utc_datetime_usec)
    end

    create table(:book_series_author_joins, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:book_series_id, references(:book_series, type: :uuid), null: false)
      add(:author_id, references(:authors, type: :uuid), null: false)

      timestamps(type: :utc_datetime_usec)
    end

    create(index(:book_series_author_joins, [:book_series_id, :author_id]))
    create(index(:book_series_author_joins, [:author_id, :book_series_id]))

    create table(:books, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:book_series_id, references(:book_series, type: :uuid), null: true)
      add(:title, :string, null: false)
      add(:description, :text, null: true)
      add(:short_description, :string, null: true)
      add(:published_at, :utc_datetime_usec, null: true)
      add(:order, :decimal, null: true)
      add(:hidden, :boolean, null: false, default: false)

      timestamps(type: :utc_datetime_usec)
    end

    create(index(:books, [:book_series_id, :hidden, :order]))

    create table(:book_genre_joins, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:book_id, references(:books, type: :uuid), null: false)
      add(:book_genra_id, references(:book_genres, type: :uuid), null: false)

      timestamps(type: :utc_datetime_usec)
    end

    create(index(:book_genre_joins, [:book_genra_id, :book_id]))
    create(index(:book_genre_joins, [:book_id, :book_genra_id]))

    create table(:book_editions, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:book_id, references(:books, type: :uuid), null: false)
      add(:title, :string, null: false)
      add(:format, :integer, null: false, default: 1)
      add(:page_count, :decimal, null: true)
      add(:published_at, :utc_datetime_usec, null: true)
      add(:published_by, :string, null: true)
      add(:isbn, :string, null: true)
      add(:asin, :string, null: true)
      add(:language, :string, null: true)
      add(:cover, :string, null: true)
      add(:featured, :boolean, null: false, default: true)
      add(:hidden, :boolean, null: false, default: false)

      timestamps(type: :utc_datetime_usec)
    end

    create(index(:book_editions, [:book_id, :hidden, :featured, :published_at]))
    create(index(:book_editions, [:book_id, :hidden, :format, :published_at]))
    create(index(:book_editions, [:isbn]))
    create(index(:book_editions, [:asin]))

    create table(:book_edition_author_joins, primary_key: false) do
      add(:id, :uuid, primary_key: true)
      add(:book_edition_id, references(:book_editions, type: :uuid), null: false)
      add(:author_id, references(:authors, type: :uuid), null: false)

      timestamps(type: :utc_datetime_usec)
    end

    create(index(:book_edition_author_joins, [:book_edition_id, :author_id]))
    create(index(:book_edition_author_joins, [:author_id, :book_edition_id]))
  end
end
