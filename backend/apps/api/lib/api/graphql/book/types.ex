defmodule Api.Graphql.Book.Types do
  @moduledoc """
  Book Types
  """

  use Api, :types

  alias Api.Graphql.Book.Resolvers

  object :book do
    id()
    field(:title, :string)
    field(:published_at, :datetime)
    field(:order, :decimal)
    field(:genres, list_of(:string), do: resolve(&Resolvers.genres/3))

    field(:book_series, :book_series, resolve: Dataloader.dataloader(:ecto))
    field(:featured_edition, :book_edition, do: resolve(&Resolvers.featured_edition/3))

    connection field(:editions, node_type: :book_edition) do
      resolve(&Resolvers.editions/3)
    end
  end

  object :book_queries do
    field :book, :book do
      arg(:id, non_null(:id))

      middleware(SetScope, type: :book, id: :id)
      resolve(&Resolvers.book/2)
    end
  end
end
