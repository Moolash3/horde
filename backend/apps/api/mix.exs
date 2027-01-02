defmodule Api.MixProject do
  use Mix.Project

  def project do
    [
      app: :api,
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

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {Api.Application, []},
      extra_applications: [:logger, :runtime_tools]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      {:external, in_umbrella: true},
      {:horde, in_umbrella: true},
      {:rate_limit, in_umbrella: true},
      {:search, in_umbrella: true},
      {:util, in_umbrella: true},
      {:absinthe, "1.14.2"},
      {:absinthe_plug, "~> 1.6.1"},
      {:absinthe_relay, "~> 2.0.0"},
      {:cors_plug,
       git: "https://github.com/Tiltify/cors_plug",
       ref: "ea1b0a2ca9dce960704ca1be60043f8775c8b817"},
      {:guardian, "~> 2.5"},
      {:phoenix, "~> 1.8.19"},
      {:phoenix_live_dashboard, "~> 0.8.3"},
      {:plug, "~> 1.21.0", override: true},
      {:req, "~> 0.7.5"},
      {:telemetry_metrics, "~> 1.0"},
      {:telemetry_poller, "~> 1.0"},
      {:dns_cluster, "~> 0.2.0"},
      {:bandit, "~> 1.5"},
      {:wax_, "~> 0.7.2"}
    ]
  end
end
