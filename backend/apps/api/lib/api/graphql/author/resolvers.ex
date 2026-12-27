defmodule Api.Graphql.Author.Resolvers do
  @moduledoc """
  Author Resolvers
  """

  @spec author(args :: %{required(:id) => String.t()}, resolution :: Absinthe.Resolution.t()) ::
          {:ok, Horde.Author.t()} | {:error, term()}
  def author(%{id: id}, %Absinthe.Resolution{}) do
    Horde.Author.Repo.Okable.get(id)
  end
end
