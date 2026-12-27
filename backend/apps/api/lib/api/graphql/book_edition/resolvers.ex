defmodule Api.Graphql.BookEdition.Resolvers do
  @moduledoc """
  Book Edition Resolvers
  """

  @spec book_edition(
          args :: %{required(:id) => String.t()},
          resolution :: Absinthe.Resolution.t()
        ) ::
          {:ok, Horde.BookEdition.t()} | {:error, term()}
  def book_edition(%{id: id}, %Absinthe.Resolution{}) do
    Horde.BookEdition.Repo.Okable.get_public(id)
  end
end
