defmodule Api.Graphql.Schema do
  @moduledoc """
  GraphQL Horde Schema
  """

  use Absinthe.Schema
  use Absinthe.Relay.Schema, :modern

  use Api.Graphql.Absinthe.Dataloader

  import_types(Absinthe.Plug.Types)
  import_types(Absinthe.Type.Custom)

  import_types(Api.Graphql.Types)
  import_types(Api.Graphql.Author.Types)
  import_types(Api.Graphql.Book.Types)
  import_types(Api.Graphql.BookEdition.Types)
  import_types(Api.Graphql.BookSeries.Types)

  query do
    import_fields(:author_queries)
    import_fields(:book_queries)
    import_fields(:book_edition_queries)
    import_fields(:book_series_queries)
  end

  #  mutation do
  # end

  def middleware(middleware, _field, _object) do
    middleware ++ [Api.Graphql.Middleware.FormatErrors]
  end
end
