import Config

config :hoa, Oban,
  notifier: Oban.Notifiers.Postgres,
  engine: Oban.Engines.Basic,
  repo: Horde.Repo,
  lifeline: Oban.Lifeline,
  pruner: Oban.Pruner,
  cron: [crontab: []],
  queues: [
    default: 10
  ]

import_config "#{Mix.env()}.exs"
