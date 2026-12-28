defmodule Api.Graphql.Author.Resolvers do
  @moduledoc """
  Author Resolvers
  """

  @spec author(args :: %{required(:id) => String.t()}, resolution :: Absinthe.Resolution.t()) ::
          {:ok, Horde.Author.t()} | {:error, term()}
  def author(%{id: id}, %Absinthe.Resolution{}) do
    Horde.Author.Repo.Okable.get(id)
  end

  @spec book_series(
          author :: Horde.Author.t(),
          args :: %{
            optional(:after) => String.t(),
            optional(:before) => String.t(),
            optional(:first) => integer(),
            optional(:last) => integer()
          },
          resolution :: Absinthe.Resolution.t()
        ) :: {:ok, Absinthe.Relay.Connection.t()} | {:error, term()}
  def book_series(%Horde.Author{} = author, args, %Absinthe.Resolution{}) do
    author
    |> Ecto.assoc(:book_series)
    |> Absinthe.Relay.Connection.from_query(&Horde.Repo.all/1, args)
  end
end
