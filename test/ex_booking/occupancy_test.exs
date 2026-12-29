defmodule ExBooking.OccupancyTest do
  @moduledoc false

  use ExUnit.Case, async: true
  use ExUnitProperties

  alias ExBooking.Availability
  alias ExBooking.AvailabilityRule
  alias ExBooking.Interval
  alias ExBooking.MeetingType
  alias ExBooking.Occupancy
  alias ExBooking.Request
  alias ExBooking.Reservation
  alias ExBooking.Resource

  doctest ExBooking.Occupancy

  @monday ~U[2027-01-04 10:00:00Z]
  @minute 60_000_000

  @tag audit: :a17
  test "a tied boundary never combines departing and arriving groups" do
    bookings = [{-2, 0, 3}, {0, 4, 2}, {0, 4, 2}]
    one_tick = [{-1, 1, 5} | bookings]
    assert peak(bookings, -2, 4) == 4
    assert peak(one_tick, -2, 0) == 8
    assert peak(one_tick, 0, 1) == 9
    assert peak(one_tick, 1, 4) == 4
    assert peak(one_tick, 4, 5) == 0
  end

  @tag audit: :a17
  property "peak agrees with direct counts at every possible increase" do
    check all(
            rows <- list_of(reservation(-40..40, 35), max_length: 60),
            first <- integer(-50..80),
            width <- integer(1..120),
            max_runs: 300
          ) do
      last = first + width
      starts = for {a, _, _} <- rows, a > first and a < last, do: a

      expected =
        Enum.max(
          for t <- [first | starts] do
            Enum.sum(for {a, b, weight} <- rows, a <= t and t < b, do: weight)
          end
        )

      assert peak(rows, first, last) == expected
      assert peak(Enum.reverse(rows), first, last) == expected
    end
  end

  @tag audit: :a17
  property "indexed pool search and single-request validation agree on a buffered grid" do
    check all(
            rows <- list_of(reservation(-5..34, 30), max_length: 32),
            capacity <- integer(1..40),
            required <- integer(1..8),
            buffer <- integer(0..4),
            extra <- integer(1..4),
            busy_at <- integer(-3..33)
          ) do
      meeting = %MeetingType{
        id: "pool",
        duration_min: 10,
        slot_interval_min: 5,
        participants: :pool,
        capacity_required: required,
        buffers: %{before_min: buffer, after_min: 4 - buffer}
      }

      bookings = for {a, b, n} <- rows, do: booking(@monday, a * @minute, b * @minute + 1, n)

      room = %Resource{
        id: "room",
        timezone: "Etc/UTC",
        capacity: capacity,
        reservations: bookings
      }

      boundary = DateTime.add(@monday, busy_at, :minute)
      busy = Interval.new!(boundary, DateTime.add(boundary, 1, :microsecond))
      other = %Resource{id: "other", timezone: "Etc/UTC", capacity: extra, busy: [busy]}

      rule = %AvailabilityRule{
        timezone: "Etc/UTC",
        windows: [%{weekday: 1, start_time: ~T[10:00:00], end_time: ~T[10:30:00]}]
      }

      now = DateTime.add(@monday, -1, :day)
      opts = [now: now, from: @monday, until: DateTime.add(@monday, 30, :minute)]
      assert {:ok, slots} = ExBooking.available_slots(meeting, [room, other], [rule, rule], opts)
      assert {:ok, ^slots} = ExBooking.available_slots(meeting, [other, room], [rule, rule], opts)

      for offset <- 0..20//5 do
        start = DateTime.add(@monday, offset, :minute)
        slot = Interval.new!(start, DateTime.add(start, 10, :minute))
        request = %Request{meeting_type_id: "pool", invitee_timezone: "Etc/UTC", slot: slot}
        answer = Availability.eligible(request, meeting, [room, other], [rule, rule], now)
        offered = %{slot | kind: :available} in slots
        assert match?({:ok, [_ | _]}, answer) == offered
      end
    end
  end

  defp reservation(range, width) do
    gen all(a <- integer(range), n <- integer(1..width), seats <- integer(1..8)) do
      {a, a + n, seats}
    end
  end

  defp peak(rows, first, last) do
    bookings = for {a, b, n} <- rows, do: booking(~U[1970-01-01 00:00:00.000000Z], a, b, n)
    Occupancy.peak(Occupancy.index(bookings), first, last)
  end

  defp booking(base, a, b, seats) do
    first = DateTime.add(base, a, :microsecond)
    last = DateTime.add(base, b, :microsecond)
    %Reservation{interval: Interval.new!(first, last), capacity_consumed: seats}
  end
end
