# mix.exs excerpt — versions, dependencies and the release.
defmodule MyApp.MixProject do
  use Mix.Project

  def project do
    [
      app: :my_app,
      version: "0.1.0",
      # Must accept the Elixir version mise pins; Mix refuses to run otherwise.
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      releases: releases()
    ]
  end

  defp deps do
    [
      {:phoenix, "~> 1.8"},
      {:ecto_sql, "~> 3.13"},
      # Dev/test tools: never in the release, never started as applications.
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false}
      # Never `runtime: false` or `only:` on a library the code calls at run
      # time: it is left out of the release and the call crashes there.
    ]
  end

  defp releases do
    [
      my_app: [
        # Defaults, spelled out: ERTS ships inside the release, and both the
        # Unix and the Windows (.bat) start scripts are generated.
        include_erts: true,
        include_executables_for: [:unix, :windows]
        # :validate_compile_env stays at its default (true).
      ]
    ]
  end
end
