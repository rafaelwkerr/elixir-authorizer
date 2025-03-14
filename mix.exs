defmodule Authorizer.MixProject do
  @moduledoc """
    Mix project configuration
  """
  use Mix.Project

  def project do
    [
      app: :authorizer,
      name: "Authorizer",
      version: "0.1.0",
      elixir: "~> 1.9",
      start_permanent: Mix.env() == :prod,
      escript: escript_config(),
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger, :timex, :tzdata],
      mod: {Authorizer.Application, []}
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:ex_doc, "~> 0.19", only: :dev, runtime: false},
      {:json, "~> 1.0"},
      {:timex, "~> 3.5"},
      {:mix_test_watch, "~> 0.5", only: :dev, runtime: false },
      {:credo, "~> 1.2", only: [:dev, :test], runtime: false }
    ]
  end

  defp escript_config do
    [
      main_module: Authorizer
    ]
  end
end
