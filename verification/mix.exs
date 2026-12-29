defmodule ExBooking.Verification.MixProject do
  use Mix.Project

  def project do
    [
      app: :ex_booking_verification,
      version: "0.1.0",
      elixir: "~> 1.18",
      elixirc_paths: ["lib", Path.expand("../lib/ex_booking/occupancy.ex", __DIR__)],
      deps: [
        # Check the compiled range lookup without shipping a solver in ExBooking.
        {:sequent,
         github: "futhr/sequent", ref: "ffb4dbf6dd3db627fe24b10d736e457da47b4e8c", runtime: false}
      ]
    ]
  end
end
