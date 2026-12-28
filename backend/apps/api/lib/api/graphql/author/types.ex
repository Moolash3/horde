defmodule Api.Graphql.Author.Types do
  @moduledoc """
  Author Types
  """

  use Api, :types

  alias Api.Graphql.Author.Resolvers

  enum :author_type do
    value(:writer)
    value(:illustrator)
  end

  object :author do
    id()
    image(:avatar)
    field(:name, :string)
    field(:bio, :string)
    field(:type, :author_type)

    connection field(:book_series, node_type: :book_series) do
      resolve(&Resolvers.book_series/3)
    end
  end

  object :author_queries do
    field :author, :author do
      arg(:id, non_null(:id))

      middleware(SetScope, type: :author, id: :id)
      resolve(&Resolvers.author/2)
    end
  end
end
