defmodule Horde.MixProject do
  use Mix.Project

  def project do
    [
      app: :horde,
      version: "0.1.0",
      build_path: "../../_build",
      config_path: "../../config/config.exs",
      deps_path: "../../deps",
      lockfile: "../../mix.lock",
      elixir: "~> 1.20.5",
      elixirc_paths: elixirc_paths(Mix.env()),
      compilers: Mix.compilers(),
      start_permanent: Mix.env() == :prod,
      test_coverage: [tool: ExCoveralls],
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      mod: {Horde.Application, []},
      extra_applications: [:logger, :runtime_tools, :httpoison, :poison]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test),
    do: ["lib", "test/support", "test/factories", "test/fakes", "test/helpers"]

  defp elixirc_paths(_), do: ["lib"]

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:argon2_elixir, "~> 4.0"},
      {:bandit, "~> 1.12"},
      {:cachex, "~> 4.1.1"},
      {:cloak_ecto, "~> 1.2"},
      {:cloak, "~> 1.1"},
      {:dataloader, "~> 2.0"},
      {:decimal, "~> 3.2.1"},
      {:dialyxir, "~> 1.4.6", only: [:dev, :test], runtime: false},
      {:ecto_network, "~> 1.5.0"},
      {:ecto_sql, "~> 3.15.0"},
      {:ex_crypto, "~> 0.10"},
      {:ex_machina, "~> 2.8", only: :test},
      {:expletive, "~> 0.1.6"},
      {:faker_fork,
       git: "https://github.com/Tiltify/faker_fork",
       ref: "a9c0679666f3ccd362724c85c2267e84cbea469f"},
      {:gettext, "~> 1.0"},
      {:httpoison, "~> 3.0"},
      {:joken, "~> 2.6"},
      {:oban, "~> 2.24.3"},
      {:postgrex, "~> 0.23.0"},
      {:redix, "~> 1.10.0"},
      {:swoosh, "~> 1.30"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:telemetry, "~> 1.1"},
      {:timex, "~> 4.0"},
      {:tzdata, "~> 1.2"},
      {:uniq, "~> 0.6"}
    ]
  end
end
