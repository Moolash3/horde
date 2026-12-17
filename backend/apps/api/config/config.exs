# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

# Configures the endpoint
config :api, ApiWeb.Endpoint,
  adapter: Bandit.PhoenixAdapter,
  secret_key_base: System.get_env("SECRET_KEY_BASE", "asdf"),
  url: [host: "localhost", port: 4210],
  render_errors: [
    formats: [json: ApiWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: ApiWeb.PubSub,
  live_view: [signing_salt: "eRrpHr9M"]

config :absinthe,
  max_query_depth: 10

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
