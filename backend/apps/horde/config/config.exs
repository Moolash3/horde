import Config

config :horde, Horde.Repo,
  username: System.get_env("DB_USER"),
  password: System.get_env("DB_PASS"),
  database: "horde_development",
  hostname: System.get_env("DB_HOST"),
  prepare: :named,
  parameters: [plan_cache_mode: "force_custom_plan"],
  port: 5432,
  pool_size: 2

import_config "#{Mix.env()}.exs"
