defmodule Hoa.MixProject do
  use Mix.Project

  def project do
    [
      app: :hoa,
      version: "0.1.0",
      build_path: "../../_build",
      config_path: "../../config/config.exs",
      deps_path: "../../deps",
      lockfile: "../../mix.lock",
      elixir: "~> 1.20.5",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  def application do
    [
      mod: {Hoa.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:external, in_umbrella: true},
      {:horde, in_umbrella: true},
      {:search, in_umbrella: true},
      {:decimal, "~> 3.2.1"},
      {:oban, "~> 2.24.3"},
      {:req, "~> 0.7"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry, "~> 1.1"}
    ]
  end
end
