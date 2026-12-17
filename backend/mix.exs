defmodule Backend.MixProject do
  use Mix.Project

  def project do
    [
      apps_path: "apps",
      version: "0.1.0",
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      test_paths: test_paths(),
      test_coverage: [tool: ExCoveralls],
      listeners: [Phoenix.CodeReloader],
      hex: hex_audit(),
    ]
  end

  # Dependencies listed here are available only for this
  # project and cannot be accessed from applications inside
  # the apps folder.
  #
  # Run "mix help deps" for examples and options.
  defp deps do
    [
      {:credo, "~> 1.7.19", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4.5", only: [:dev, :test], runtime: false},
      {:excoveralls, "~> 0.7", only: :test},
      {:ex_doc, ">= 0.0.0", only: :dev, runtime: false}
    ]
  end

    defp test_paths do
    "apps/*/test" |> Path.wildcard() |> Enum.sort()
  end

    defp aliases do
    [
      compile: ["compile --warnings-as-errors"],
      "ecto.migrate": [
        "ecto.migrate",
        "ecto.dump"
      ],
      "ecto.reset": [
        "ecto.drop  --quiet -r Horde.Repo",
        "ecto.create --quiet -r Horde.Repo",
        "ecto.load --quiet -r Horde.Repo"
      ],
      test: ["ecto.reset", "test"]
    ]
  end

    defp hex_audit do
    [
      ignore_advisories: [
        # cloak and cloak_ecto, no patched release exists. Our only cipher is
        # Cloak.Ciphers.AES.GCM (Horde.Vault), which authenticates its
        # ciphertext, and we define no Cloak.Ecto.PBKDF2 fields.
        # Cloak.Ciphers.AES.CTR, no MAC
        "CVE-2026-95105",
        # Cloak.Ecto.PBKDF2 ignores :iterations
        "CVE-2026-94206"
      ]
    ]
  end
end
