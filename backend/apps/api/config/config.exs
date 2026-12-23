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

config :api, Api.Guardian,
  issuer: "ApiWeb",
  secret_key:
    System.get_env(
      "SECRET_KEY_BASE",
      "BY8grm00++tVtByLhHG15he/3GlUG0rOSLmP2/2cbIRwdR4xJk1RHvqGHPFuNcF8"
    ),
  ttl: {1, :days}

config :api, ApiWeb.AuthAccessPipeline,
  module: Api.Guardian,
  error_handler: ApiWeb.AuthErrorHandler

config :absinthe,
  max_query_depth: 10

config :wax_,
  origin: System.get_env("URL", "http://localhost:4100"),
  rp_id: :auto,
  update_metadata: true,
  allowed_attestation_types: [:basic, :uncertain, :attca, :self],
  metadata_dir: "priv/fido2_metadata/"

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
