defmodule Api.Graphql.Book.Resolvers do
  @moduledoc """
  Book Resolvers
  """

  require Ecto.Query

  @spec book(args :: %{required(:id) => String.t()}, resolution :: Absinthe.Resolution.t()) ::
          {:ok, Horde.Book.t()} | {:error, term()}
  def book(%{id: id}, %Absinthe.Resolution{}) do
    Horde.Book.Repo.Okable.get_public(id)
  end

  @spec genres(
          book :: Horde.Book.t(),
          args :: term(),
          resolution :: Absinthe.Resolution.t()
        ) :: {:ok, list(String.t()) | []}
  def genres(%Horde.Book{} = book, _args, %Absinthe.Resolution{}) do
    book
    |> Ecto.assoc(:book_genres)
    |> Ecto.Query.select([bg], bg.tag)
    |> Horde.Repo.all()
    |> then(&{:ok, &1})
  end

  @spec featured_edition(
          book :: Horde.Book.t(),
          args :: term(),
          resolution :: Absinthe.Resolution.t()
        ) :: {:ok, Horde.BookEdition.t()} | {:error, 404}
  def featured_edition(%Horde.Book{} = book, _args, %Absinthe.Resolution{}) do
    Horde.BookEdition
    |> Ecto.Query.where([be], be.book_id == ^book.id)
    |> Ecto.Query.where([be], be.hidden == false)
    |> Ecto.Query.where([be], be.featured == true)
    |> Api.Graphql.Repo.one()
  end

  @spec editions(
          book :: Horde.Book.t(),
          args :: %{
            optional(:after) => String.t(),
            optional(:before) => String.t(),
            optional(:first) => integer(),
            optional(:last) => integer()
          },
          resolution :: Absinthe.Resolution.t()
        ) :: {:ok, Absinthe.Relay.Connection.t()} | {:error, term()}
  def editions(%Horde.Book{} = book, args, %Absinthe.Resolution{}) do
    book
    |> Ecto.assoc(:public_book_editions)
    |> Ecto.Query.order_by([pbe], desc: pbe.published_at)
    |> Absinthe.Relay.Connection.from_query(&Horde.Repo.all/1, args)
  end
end
