import Config

config :external, External.Meilisearch,
  http: External.Meilisearch.HTTPMock,
  api_url: System.get_env("MEILISEARCH_API_URL", "http://meilisearch:7700"),
  api_key:
    System.get_env("MEILISEARCH_MASTER_KEY", "kXGs1I3kTGiskq0ygn8MuO5Fq-wYmeL-r-orn1Nr_3g"),
  search_key:
    System.get_env("MEILISEARCH_SEARCH_KEY", "kXGs1I3kTGiskq0ygn8MuO5Fq-wYmeL-r-orn1Nr_3g")
