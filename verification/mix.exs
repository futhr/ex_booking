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
        {:sequent, "0.1.0-dev.1", runtime: false}
      ]
    ]
  end
end
