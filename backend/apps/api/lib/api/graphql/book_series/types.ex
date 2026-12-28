defmodule Api.Graphql.BookSeries.Types do
  @moduledoc """
  Book Series Types
  """

  use Api, :types

  alias Api.Graphql.BookSeries.Resolvers

  connection(:book_series, node_type: :book_series)

  object :book_series do
    id()
    image(:cover)
    field(:title, :string)

    field(:books, list_of(:book), resolve: Dataloader.dataloader(:ecto))
    field(:authors, list_of(:author), resolve: Dataloader.dataloader(:ecto))
  end

  object :book_series_queries do
    field :book_series, :book_series do
      arg(:id, non_null(:id))

      middleware(SetScope, type: :book_series, id: :id)
      resolve(&Resolvers.book_series/2)
    end
  end
end
