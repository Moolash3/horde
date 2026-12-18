# This file is responsible for configuring your umbrella
# and **all applications** and their dependencies with the
# help of the Config module.
#
# Note that all applications in your umbrella share the
# same configuration and dependencies, which is why they
# all use the same configuration file. If you want different
# configurations or dependencies per app, it is best to
# move said applications out of the umbrella.
# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :tzdata, :autoupdate, :disabled

config :rate_limit, env: config_env()

config :horde,
  url: System.get_env("URL", "horde.ing"),
  host: System.get_env("HOST", "horde.ing"),
  ecto_repos: [Horde.Repo]

config :horde, Horde.Repo,
  migration_source: "ecto_schema_migrations",
  prepare: :named,
  parameters: [plan_cache_mode: "force_custom_plan"]

# Configure the endpoint
config :api, ApiWeb.Endpoint,
  secret_key_base: System.get_env("SECRET_KEY_BASE", "asdf"),
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: ApiWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: Api.PubSub,
  live_view: [signing_salt: "VFJ1Zhff"]

# Configure the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :horde, Horde.Mailer, adapter: Swoosh.Adapters.Local

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, JSON

config :redix,
  redis_host: System.get_env("VALKEY_HOST", "valkey"),
  redis_password: System.get_env("VALKEY_PASSWORD")

# Import application specifc config from each application
for config <- "../apps/*/config/config.exs" |> Path.expand(__DIR__) |> Path.wildcard() do
  import_config config
end

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"

# Sample configuration:
#
#     config :logger, :default_handler,
#       level: :info
#
#     config :logger, :default_formatter,
#       format: "$date $time [$level] $metadata$message\n",
#       metadata: [:user_id]
#
