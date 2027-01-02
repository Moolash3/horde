defmodule ApiWeb.SearchControllerTest do
  use ApiWeb.ConnCase
  import Mox

  describe "search/2" do
    test "nil params doesnt make a query", %{conn: conn} do
      response =
        conn
        |> post(~p"/search/multi-search", nil)

      assert response.resp_body
    end

    test "can query public search", %{conn: conn} do
      External.Meilisearch.HTTPMock
      |> expect(:post, fn _, _, _ ->
        {:ok, %{status: 200, body: %{"queries" => []}}}
      end)

      response =
        conn
        |> post(
          ~p"/search/multi-search",
          %{
            "queries" => [
              %{
                hitsPerPage: 4,
                indexUid: "book_editions",
                page: 1
              }
            ]
          }
        )

      assert response.resp_body
    end

    test "can query public search when authenticated", %{conn: conn} do
      user = insert(:user)

      External.Meilisearch.HTTPMock
      |> expect(:post, fn _, _, _ ->
        {:ok, %{status: 200, body: %{"queries" => []}}}
      end)

      response =
        conn
        |> assign_current_user(user)
        |> post(
          ~p"/search/multi-search",
          %{
            "queries" => [
              %{
                hitsPerPage: 4,
                indexUid: "book_editions",
                page: 1
              }
            ]
          }
        )

      assert response.resp_body
    end

    test "clamps totals to max total hits", %{conn: conn} do
      External.Meilisearch.HTTPMock
      |> expect(:post, fn _, _, _ ->
        {:ok,
         %{
           status: 200,
           body: %{
             "results" => [
               %{"totalHits" => 5179, "totalPages" => 216, "hitsPerPage" => 24, "page" => 43},
               %{"totalHits" => 50, "totalPages" => 3, "hitsPerPage" => 24, "page" => 1},
               %{"estimatedTotalHits" => 5179, "limit" => 25, "offset" => 0}
             ]
           }
         }}
      end)

      response =
        conn
        |> post(~p"/search/multi-search", %{
          "queries" => [%{hitsPerPage: 24, indexUid: "book_editions", page: 43}]
        })

      assert %{
               "results" => [
                 %{"totalHits" => 1000, "totalPages" => 42},
                 %{"totalHits" => 50, "totalPages" => 3},
                 %{"estimatedTotalHits" => 1000}
               ]
             } = JSON.decode!(response.resp_body)
    end
  end
end
