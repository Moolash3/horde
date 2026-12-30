defmodule ApiWeb.Graphql.BookEdition.QueryTest do
  use ApiWeb.ConnCase, async: true

  @query """
  query BookEdition($id: ID!) {
    bookEdition(id: $id) {
      id
      title
      description
      pageCount
      publishedAt
      publishedBy
      isbn
      asin
      language
      featured
      format
      authors {
        id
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
               "bookEdition" => nil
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
               "bookEdition" => nil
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

  test "valid uuid returns book_edition", %{conn: conn} do
    book_edition = insert(:book_edition)

    variables = %{
      id: book_edition.id
    }

    assert %{
             "data" => %{
               "bookEdition" => %{
                 "id" => id,
                 "title" => title,
                 "description" => description,
                 "pageCount" => page_count,
                 "publishedAt" => published_at,
                 "publishedBy" => published_by,
                 "isbn" => isbn,
                 "asin" => asin,
                 "language" => language,
                 "featured" => true,
                 "format" => "PHYSICAL"
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == book_edition.id
    assert title == book_edition.title
    assert description == book_edition.description
    assert Decimal.new(page_count) == book_edition.page_count
    assert published_at == DateTime.to_iso8601(book_edition.published_at)
    assert published_by == book_edition.published_by
    assert isbn == book_edition.isbn
    assert asin == book_edition.asin
    assert language == book_edition.language
  end

  test "returns authors", %{conn: conn} do
    author = insert(:author)
    book_edition = insert(:book_edition) |> with_author_join(%{author: author})

    variables = %{
      id: book_edition.id
    }

    assert %{
             "data" => %{
               "bookEdition" => %{
                 "id" => id,
                 "title" => title,
                 "description" => description,
                 "pageCount" => page_count,
                 "publishedAt" => published_at,
                 "publishedBy" => published_by,
                 "isbn" => isbn,
                 "asin" => asin,
                 "language" => language,
                 "featured" => true,
                 "format" => "PHYSICAL",
                 "authors" => authors
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == book_edition.id
    assert title == book_edition.title
    assert description == book_edition.description
    assert Decimal.new(page_count) == book_edition.page_count
    assert published_at == DateTime.to_iso8601(book_edition.published_at)
    assert published_by == book_edition.published_by
    assert isbn == book_edition.isbn
    assert asin == book_edition.asin
    assert language == book_edition.language

    assert Enum.count(authors) == 1
  end
end
