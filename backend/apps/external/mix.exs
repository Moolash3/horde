defmodule External.MixProject do
  use Mix.Project

  def project do
    [
      app: :external,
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

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger, :cachex],
      mod: {External.Application, []}
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:rate_limit, in_umbrella: true},
      {:util, in_umbrella: true},
      {:cachex, "~> 4.1.1"},
      {:finch, "~> 0.25.0"},
      {:mox, "~> 1.0", only: :test},
      {:req, "~> 0.7"}
    ]
  end
end
