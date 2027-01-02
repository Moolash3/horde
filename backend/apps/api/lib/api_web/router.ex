defmodule ApiWeb.Router do
  use ApiWeb, :router

  pipeline :browser do
    plug(:accepts, ["html"])
    plug(:fetch_session)
    plug(:fetch_flash)
    plug(:protect_from_forgery)
    plug(:put_secure_browser_headers)
  end

  pipeline :api do
    plug(:accepts, ["json"])
    plug(CORSPlug, origin: &Horde.Cors.origin/0)
    plug(ApiWeb.Plugs.RouteError)
  end

  pipeline :graphql do
    plug(Api.Graphql.Absinthe.RejectBatch)
  end

  pipeline :search do
    plug(:accepts, ["json"])
    plug(CORSPlug, origin: &Horde.Cors.origin/0)
    plug(ApiWeb.Plugs.RouteError)
  end

  scope "/auth", ApiWeb do
    pipe_through([:browser, :api])

    post("/credential", CredentialController, :index)
    post("/credential/validate", CredentialController, :validate)

    get("/register_key", RegisterKeyController, :index)
    post("/register_key", RegisterKeyController, :validate)

    post("/register", RegistrationController, :index)
    post("/register/validate", RegistrationController, :validate)

    post("/logout", LogoutController, :index)
  end

  scope "/search" do
    pipe_through([:search])

    post("/multi-search", ApiWeb.SearchController, :search)
    options("/multi-search", ApiWeb.SearchController, :search)
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:api, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through([:fetch_session, :protect_from_forgery])

      live_dashboard("/dashboard", metrics: ApiWeb.Telemetry)
      forward("/mailbox", Plug.Swoosh.MailboxPreview)
    end

    scope "/gql" do
      pipe_through([:api])

      forward(
        "/graphiql",
        Absinthe.Plug.GraphiQL,
        schema: Api.Graphql.Schema,
        json_codec: Util.JSON,
        interface: :simple
      )
    end
  end

  scope "/gql" do
    pipe_through([:api, :graphql])

    forward("/", Absinthe.Plug,
      schema: Api.Graphql.Schema,
      json_codec: Util.JSON
    )
  end
end
