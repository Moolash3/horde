defmodule ApiWeb.ConnCase do
  @moduledoc """
  This module defines the test case to be used by
  tests that require setting up a connection.

  Such tests rely on `Phoenix.ConnTest` and also
  import other functionality to make it easier
  to build common data structures and query the data layer.

  Finally, if the test case interacts with the database,
  we enable the SQL sandbox, so changes done to the database
  are reverted at the end of every test. If you are using
  PostgreSQL, you can even run database tests asynchronously
  by setting `use ApiWeb.ConnCase, async: true`, although
  this option is not recommended for other databases.
  """

  use ExUnit.CaseTemplate

  @endpoint ApiWeb.Endpoint
  import Phoenix.ConnTest
  use ApiWeb, :verified_routes

  using do
    quote do
      # The default endpoint for testing
      @endpoint ApiWeb.Endpoint

      use ApiWeb, :verified_routes

      # Import conveniences for testing with connections
      import Plug.Conn
      import Phoenix.ConnTest
      import ApiWeb.ConnCase
      import Swoosh.TestAssertions
      import Horde.DataCase
      import Horde.Factory
    end
  end

  setup tags do
    pid = Ecto.Adapters.SQL.Sandbox.start_owner!(Horde.Repo, shared: not tags[:async])

    on_exit(fn ->
      Ecto.Adapters.SQL.Sandbox.stop_owner(pid)
    end)

    conn =
      Phoenix.ConnTest.build_conn()
      |> Plug.Test.init_test_session(%{})

    {:ok, conn: conn}
  end

  @spec assign_current_user(conn :: Plug.Conn.t(), user :: Horde.User.t()) :: Plug.Conn.t()
  def assign_current_user(%Plug.Conn{} = conn, %Horde.User{} = user) do
    {:ok, token, _claims} = Api.Guardian.encode_and_sign(user)

    conn
    |> Guardian.Plug.put_current_token(token)
    |> ApiWeb.Plugs.Context.call(nil)
  end

  def gql(%Plug.Conn{} = conn, params) do
    conn
    |> post(~p"/gql", params)
    |> json_response(200)
  end
end
