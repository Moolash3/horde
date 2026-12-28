defmodule Api.Graphql.BookSeries.Resolvers do
  @moduledoc """
  Book Series Resolvers
  """

  @spec book_series(
          args :: %{required(:id) => String.t()},
          resolution :: Absinthe.Resolution.t()
        ) ::
          {:ok, Horde.BookSeries.t()} | {:error, term()}
  def book_series(%{id: id}, %Absinthe.Resolution{}) do
    Horde.BookSeries.Repo.Okable.get(id)
  end
end
