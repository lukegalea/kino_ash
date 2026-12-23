defmodule KinoAsh.MixProject do
  use Mix.Project

  @version "0.1.0"
  @description "Show an Ash resource as a table and forms in a Livebook cell, read-only or writing through your Ash actions. It draws the A2UI surface that ash_a2ui describes."

  def project do
    [
      app: :kino_ash,
      version: @version,
      elixir: "~> 1.15",
      start_permanent: Mix.env() == :prod,
      elixirc_paths: elixirc_paths(Mix.env()),
      deps: deps(),
      description: @description,
      package: package()
    ]
  end

  def application do
    [
      extra_applications: [:logger],
      mod: {KinoAsh.Application, []}
    ]
  end

  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:kino, "~> 0.19"},
      # Surfaces resolve directly through ash_a2ui's encoder. Pinned to the
      # exact tree the bundle was vendored and verified against — bump
      # deliberately, re-vendoring assets/vendor when you do.
      {:ash_a2ui,
       github: "lukegalea/ash_a2ui", ref: "a170201d91503226b551d418c75b3383a76a6a46"},
      # The policy-guarded test fixture verifies its policies at compile
      # time, which needs a SAT solver; pure-Elixir, test-only.
      {:simple_sat, "~> 0.1", only: :test}
    ]
  end

  defp package do
    [
      # lib/assets/*/build carries the committed esbuild bundle (kino
      # convention) — it must ship in the package.
      files: ~w(lib assets mix.exs README.md LICENSE),
      licenses: ["MIT"],
      links: %{}
    ]
  end
end
