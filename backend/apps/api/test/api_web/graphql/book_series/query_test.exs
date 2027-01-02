defmodule ApiWeb.Graphql.BookSeries.QueryTest do
  use ApiWeb.ConnCase, async: true

  @query """
  query BookSeries($id: ID!) {
    bookSeries(id: $id) {
      id
      title
      books {
        id
      }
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
               "bookSeries" => nil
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
               "bookSeries" => nil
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

  test "valid uuid returns book_series", %{conn: conn} do
    book_series = insert(:book_series)

    variables = %{
      id: book_series.id
    }

    assert %{
             "data" => %{
               "bookSeries" => %{
                 "id" => id,
                 "title" => title
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == book_series.id
    assert title == book_series.title
  end

  test "returns books", %{conn: conn} do
    book_series = insert(:book_series)
    insert_list(10, :book, book_series: book_series)
    insert_list(10, :book, book_series: book_series, hidden: true)
    insert_list(10, :book)

    variables = %{
      id: book_series.id
    }

    assert %{
             "data" => %{
               "bookSeries" => %{
                 "id" => id,
                 "title" => title,
                 "books" => books
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == book_series.id
    assert title == book_series.title
    assert Enum.count(books) == 10
  end

  test "returns authors", %{conn: conn} do
    book_series = insert(:book_series) |> with_author_join()

    variables = %{
      id: book_series.id
    }

    assert %{
             "data" => %{
               "bookSeries" => %{
                 "id" => id,
                 "title" => title,
                 "authors" => authors
               }
             }
           } =
             conn
             |> gql(%{query: @query, variables: variables})

    assert id == book_series.id
    assert title == book_series.title
    assert Enum.count(authors) == 1
  end
end
