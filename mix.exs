defmodule LjungBox.MixProject do
  use Mix.Project

  def project do
    [
      app: :ljung_box,
      version: "0.1.0",
      elixir: "~> 1.17",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      docs: [
        main: "LjungBox",
        extras: ["README.md", "CHANGELOG.md", "LICENSE"]
      ],
      package: package(),
      description: description()
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end
    
  defp description() do
    "An Elixir implementation of the Ljung-Box test for autocorrelation in time series residuals"
  end

  defp package() do
    [
      files: ~w(lib .formatter.exs mix.exs README.md LICENSE CHANGELOG.md),
      licenses: ["Apache-2.0"],
      links: %{"GitHub" => "https://github.com/sragli/ljung_box"}
    ]
  end

  defp deps do
    [
      {:ex_doc, "~> 0.30", only: :dev, runtime: false}
    ]
  end
end
