defmodule Api.Graphql.BookEdition.Types do
  @moduledoc """
  Book Edition Types
  """

  use Api, :types

  alias Api.Graphql.BookEdition.Resolvers

  connection(:book_edition, node_type: :book_edition)

  enum :book_edition_format do
    value(:physical)
    value(:digital)
    value(:audio)
    value(:kindle)
  end

  object :book_edition do
    id()
    image(:cover)
    field(:title, :string)
    field(:description, :string)
    field(:page_count, :decimal)
    field(:published_at, :datetime)
    field(:published_by, :string)
    field(:isbn, :string)
    field(:asin, :string)
    field(:language, :string)
    field(:featured, :boolean)
    field(:format, :book_edition_format)

    field(:authors, list_of(:author), resolve: Dataloader.dataloader(:ecto))
  end

  object :book_edition_queries do
    field :book_edition, :book_edition do
      arg(:id, non_null(:id))

      middleware(SetScope, type: :book_edition, id: :id)
      resolve(&Resolvers.book_edition/2)
    end
  end
end
