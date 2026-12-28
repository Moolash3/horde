defmodule ApiWeb.Graphql.BookEdition.QueryTest do
  use ApiWeb.ConnCase, async: true

  @query """
  query BookEdition($id: ID!) {
    bookEdition(id: $id) {
      id
      name
      bio
      type
      bookSeries(first: 10) {
        edges {
          node {
            id
          }
        }
      }
    }
  }
  """

  test "non existant id errors", %{conn: conn} do
    variables = %{
      id: Ecto.UUID.generate()
    }

    assert %{
             "data" => %{
               "author" => nil
             },
             "errors" => [
               %{
                 "key" => "root",
                 "message" => "404"
               }
             ]
           } =
             conn
             |> gql(%{query: @query, variables: variables})
  end

  test "non uuid errors", %{conn: conn} do
    variables = %{
      id: "abc123"
    }

    assert %{
             "data" => %{
               "author" => nil
             },
             "errors" => [
               %{
                 "key" => "root",
                 "message" => "404"
               }
             ]
           } =
             conn
             |> gql(%{query: @query, variables: variables})
  end

  test "valid uuid returns author", %{conn: conn} do
    author = insert(:author)

    variables = %{
      id: author.id
    }

    assert %{
             "data" => %{
               "author" => %{
                 "id" => id,
                 "name" => name,
                 "bio" => bio,
                 "type" => "WRITER"
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == author.id
    assert name == author.name
    assert bio == author.bio
  end

  test "returns book_series", %{conn: conn} do
    author = insert(:author)
    insert(:book_series) |> with_author_join(%{author: author})
    insert(:book_series) |> with_author_join(%{author: author})

    variables = %{
      id: author.id
    }

    assert %{
             "data" => %{
               "author" => %{
                 "id" => id,
                 "name" => name,
                 "bio" => bio,
                 "type" => "WRITER",
                 "bookSeries" => %{
                   "edges" => edges
                 }
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == author.id
    assert name == author.name
    assert bio == author.bio

    assert Enum.count(edges) == 2
  end
end
