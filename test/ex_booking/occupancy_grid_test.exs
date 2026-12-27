defmodule ExBooking.OccupancyGridTest do
  @moduledoc false

  use ExUnit.Case, async: true

  alias ExBooking.Availability
  alias ExBooking.AvailabilityRule
  alias ExBooking.Interval
  alias ExBooking.MeetingType
  alias ExBooking.Reservation
  alias ExBooking.Resource

  defp time(n), do: DateTime.add(~U[2027-01-04 10:00:00Z], n * 60)

  test "pool admission agrees with peak occupancy including adjacent and duplicate bookings" do
    times = for a <- 0..3, b <- (a + 1)..4, do: {a, b}

    for {a, b} <- times, {c, d} <- times, need <- 1..3, busy <- [true, false] do
      available =
        3 -
          Enum.max(
            for i <- 0..3,
                do: Enum.count([{a, b}, {c, d}], fn {lo, hi} -> lo <= i and i < hi end)
          )

      reservations =
        for {lo, hi} <- [{a, b}, {c, d}],
            do: struct!(Reservation, interval: Interval.new!(time(lo), time(hi)))

      r =
        struct!(Resource,
          id: "unit",
          timezone: "Etc/UTC",
          capacity: 3,
          reservations: reservations,
          busy: if(busy, do: [Interval.new!(time(1), time(3))], else: [])
        )

      type =
        struct!(MeetingType,
          id: "pool",
          duration_min: 30,
          slot_interval_min: 30,
          participants: :pool,
          capacity_required: need
        )

      w =
        struct!(AvailabilityRule,
          timezone: "Etc/UTC",
          windows: [%{weekday: 1, start_time: ~T[10:00:00], end_time: ~T[10:30:00]}]
        )

      {:ok, slots} =
        Availability.assemble(type, [r], [w], now: time(-1440), from: time(0), until: time(31))

      assert slots != [] == (not busy and available >= need), inspect({a, b, c, d, need, busy})
    end
  end
end
