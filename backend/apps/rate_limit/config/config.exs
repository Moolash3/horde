import Config

config :rate_limit, env: config_env()

import_config "#{Mix.env()}.exs"
