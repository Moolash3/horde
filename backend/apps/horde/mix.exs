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
      {:bcrypt_elixir, "~> 3.1"},
      {:cachex, "~> 4.1.1"},
      {:cloak, "~> 1.1"},
      {:cloak_ecto, "~> 1.2"},
      {:dataloader, "~> 2.0"},
      {:decimal, "~> 3.2.1"},
      {:dialyxir, "~> 1.4.6", only: [:dev, :test], runtime: false},
      {:ecto_sql, "~> 3.15.0"},
      {:ecto_network, "~> 1.5.0"},
      {:ex_crypto, "~> 0.10"},
      {:ex_machina, "~> 2.8", only: :test},
      {:expletive, "~> 0.1.6"},
      {:gettext, "~> 1.0"},
      {:joken, "~> 2.6"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:postgrex, "~> 0.23.0"},
      {:swoosh, "~> 1.30"},
      {:telemetry, "~> 1.1"},
      {:timex, "~> 4.0"},
      {:uniq, "~> 0.6"},
      {:tzdata, "~> 1.2"}
    ]
  end
end
