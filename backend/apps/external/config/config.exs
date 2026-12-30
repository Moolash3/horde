import Config

config :external,
  env: config_env()

config :external, External.Meilisearch,
  api_url: System.get_env("MEILISEARCH_API_URL", "http://meilisearch:7700"),
  api_key:
    System.get_env("MEILISEARCH_MASTER_KEY", "kXGs1I3kTGiskq0ygn8MuO5Fq-wYmeL-r-orn1Nr_3g"),
  search_key:
    System.get_env("MEILISEARCH_SEARCH_KEY", "kXGs1I3kTGiskq0ygn8MuO5Fq-wYmeL-r-orn1Nr_3g"),
  http: External.Meilisearch.Req

import_config "#{Mix.env()}.exs"
