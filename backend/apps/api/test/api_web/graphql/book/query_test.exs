defmodule ApiWeb.Graphql.Book.QueryTest do
  use ApiWeb.ConnCase, async: true

  @query """
  query book($id: ID!) {
    book(id: $id) {
      id
      title
      publishedAt
      order
      genres
      bookSeries {
        id
      }
      featuredEdition {
        id
      }
      editions(first: 10) {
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
               "book" => nil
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
               "book" => nil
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

  test "hidden book returns 404", %{conn: conn} do
    book = insert(:book, hidden: true)

    variables = %{
      id: book.id
    }

    assert %{
             "data" => %{
               "book" => nil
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

  test "valid uuid returns book", %{conn: conn} do
    book = insert(:book)

    variables = %{
      id: book.id
    }

    assert %{
             "data" => %{
               "book" => %{
                 "id" => id,
                 "title" => title,
                 "publishedAt" => published_at,
                 "order" => "1"
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == book.id
    assert title == book.title
    assert published_at
  end

  test "returns genres", %{conn: conn} do
    book = insert(:book) |> with_book_genre()

    variables = %{
      id: book.id
    }

    assert %{
             "data" => %{
               "book" => %{
                 "id" => id,
                 "title" => title,
                 "publishedAt" => published_at,
                 "order" => "1",
                 "genres" => genres
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == book.id
    assert title == book.title
    assert published_at
    assert Enum.count(genres) == 1
  end

  test "returns book_series", %{conn: conn} do
    book_series = insert(:book_series)
    book = insert(:book, book_series: book_series)

    variables = %{
      id: book.id
    }

    assert %{
             "data" => %{
               "book" => %{
                 "id" => id,
                 "title" => title,
                 "publishedAt" => published_at,
                 "order" => "1",
                 "bookSeries" => %{
                   "id" => book_series_id
                 }
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == book.id
    assert title == book.title
    assert published_at

    assert book_series_id == book_series.id
  end

  test "returns featured_edition", %{conn: conn} do
    book = insert(:book)
    featured_edition = insert(:book_edition, book: book, featured: true)
    insert(:book_edition, book: book, featured: false)

    variables = %{
      id: book.id
    }

    assert %{
             "data" => %{
               "book" => %{
                 "id" => id,
                 "title" => title,
                 "publishedAt" => published_at,
                 "order" => "1",
                 "featuredEdition" => %{
                   "id" => featured_edition_id
                 }
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == book.id
    assert title == book.title
    assert published_at

    assert featured_edition_id == featured_edition.id
  end

  test "returns editions", %{conn: conn} do
    book = insert(:book)
    featured_edition = insert(:book_edition, book: book, featured: true)
    insert(:book_edition, book: book, featured: false)
    insert(:book_edition, book: book, featured: false, hidden: true)

    variables = %{
      id: book.id
    }

    assert %{
             "data" => %{
               "book" => %{
                 "id" => id,
                 "title" => title,
                 "publishedAt" => published_at,
                 "order" => "1",
                 "featuredEdition" => %{
                   "id" => featured_edition_id
                 },
                 "editions" => %{
                   "edges" => edges
                 }
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == book.id
    assert title == book.title
    assert published_at

    assert featured_edition_id == featured_edition.id

    assert Enum.count(edges) == 2
  end

  test "doesnt return other books editions", %{conn: conn} do
    book = insert(:book)
    book_two = insert(:book)
    insert(:book_edition, book: book_two, featured: false)
    insert(:book_edition, book: book_two, featured: false, hidden: true)

    variables = %{
      id: book.id
    }

    assert %{
             "data" => %{
               "book" => %{
                 "id" => id,
                 "title" => title,
                 "publishedAt" => published_at,
                 "order" => "1",
                 "featuredEdition" => nil,
                 "editions" => %{
                   "edges" => []
                 }
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == book.id
    assert title == book.title
    assert published_at
  end
end
