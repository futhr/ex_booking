defmodule ExBooking.RRuleTest do
  @moduledoc false

  use ExUnit.Case, async: true
  use ExUnitProperties

  alias ExBooking.RRule

  doctest ExBooking.RRule

  @dtstart ~U[2026-07-13 09:00:00Z]
  @from ~U[2026-07-13 00:00:00Z]
  @until ~U[2026-07-20 00:00:00Z]

  test "rejects empty recurrence parts and weekday elements" do
    for rule <- ["FREQ=DAILY;", ";FREQ=DAILY", "FREQ=DAILY;;COUNT=1"] do
      assert {:error, {:invalid, :rrule, :part}} = RRule.parse(rule)
    end

    for days <- ["MO,", ",MO", "MO,,WE"] do
      assert {:error, {:invalid, :rrule, :byday}} = RRule.parse("FREQ=WEEKLY;BYDAY=" <> days)
    end

    assert {:error, {:invalid, :rrule, :freq}} = RRule.parse("")
    assert {:error, {:invalid, :rrule, :freq}} = RRule.parse("RRULE:")
  end

  test "an unresolved DTSTART zone returns an argument error" do
    invalid = %{@dtstart | time_zone: "Missing/Zone"}

    assert {:error, {:invalid, :rrule, :arguments}} =
             RRule.expand("FREQ=DAILY", invalid, 30, @from, @until)
  end

  describe "parse/1" do
    test "parses the supported weekly subset" do
      assert {:ok, rule} = RRule.parse("RRULE:FREQ=WEEKLY;INTERVAL=2;COUNT=4;BYDAY=MO,WE")

      assert rule.freq == :weekly
      assert rule.interval == 2
      assert rule.count == 4
      assert rule.byday == [1, 3]
    end

    test "rejects unsupported rule parts" do
      assert {:error, {:unsupported, :rrule, "BYSETPOS"}} =
               RRule.parse("FREQ=MONTHLY;BYSETPOS=1")
    end

    test "rejects unsupported frequencies" do
      assert {:error, {:unsupported, :rrule, {:freq, "MONTHLY"}}} =
               RRule.parse("FREQ=MONTHLY")
    end

    test "rejects malformed and duplicate rule parts" do
      assert {:error, {:invalid, :rrule, :freq}} = RRule.parse("COUNT=2")
      assert {:error, {:invalid, :rrule, :part}} = RRule.parse("FREQ")

      assert {:error, {:invalid, :rrule, {:duplicate, "COUNT"}}} =
               RRule.parse("FREQ=DAILY;COUNT=1;COUNT=2")
    end

    test "rejects invalid numeric, date, and weekday values" do
      assert {:error, {:invalid, :rrule, :interval}} = RRule.parse("FREQ=DAILY;INTERVAL=0")
      assert {:error, {:invalid, :rrule, :count}} = RRule.parse("FREQ=DAILY;COUNT=never")
      assert {:error, {:invalid, :rrule, :until}} = RRule.parse("FREQ=DAILY;UNTIL=20260713")
      assert {:error, {:unsupported, :rrule, :byday}} = RRule.parse("FREQ=DAILY;BYDAY=MO")
      assert {:error, {:invalid, :rrule, :byday}} = RRule.parse("FREQ=WEEKLY;BYDAY=XX")
      assert {:error, {:invalid, :rrule, :byday}} = RRule.parse("FREQ=WEEKLY;BYDAY=")
    end

    test "rejects a sign in a number or date" do
      assert {:error, {:invalid, :rrule, :interval}} = RRule.parse("FREQ=DAILY;INTERVAL=+2")
      assert {:error, {:invalid, :rrule, :count}} = RRule.parse("FREQ=DAILY;COUNT=+3")

      for until <- ~w(+0260713T090000Z 2026+713T090000Z 20260713T+90000Z 20260713T0900-0Z) do
        assert {:error, {:invalid, :rrule, :until}} = RRule.parse("FREQ=DAILY;UNTIL=#{until}")
      end

      assert {:ok, %RRule{interval: 2, count: 3}} = RRule.parse("FREQ=DAILY;INTERVAL=2;COUNT=03")
    end
  end

  describe "expand/5" do
    test "expands daily recurrences with count" do
      assert {:ok, intervals} =
               RRule.expand("FREQ=DAILY;COUNT=3", @dtstart, 30, @from, @until)

      assert Enum.map(intervals, & &1.start_at) == [
               ~U[2026-07-13 09:00:00Z],
               ~U[2026-07-14 09:00:00Z],
               ~U[2026-07-15 09:00:00Z]
             ]
    end

    test "expands weekly recurrences with BYDAY" do
      assert {:ok, intervals} =
               RRule.expand(
                 "FREQ=WEEKLY;COUNT=3;BYDAY=MO,WE",
                 @dtstart,
                 30,
                 @from,
                 ~U[2026-07-21 00:00:00Z]
               )

      assert Enum.map(intervals, & &1.start_at) == [
               ~U[2026-07-13 09:00:00Z],
               ~U[2026-07-15 09:00:00Z],
               ~U[2026-07-20 09:00:00Z]
             ]
    end

    test "honors UNTIL and horizon bounds" do
      assert {:ok, intervals} =
               RRule.expand(
                 "FREQ=DAILY;UNTIL=20260715T090000Z",
                 @dtstart,
                 30,
                 @from,
                 @until
               )

      assert Enum.map(intervals, & &1.start_at) == [
               ~U[2026-07-13 09:00:00Z],
               ~U[2026-07-14 09:00:00Z],
               ~U[2026-07-15 09:00:00Z]
             ]
    end

    test "expands a parsed rule struct directly" do
      rule = %RRule{freq: :daily, count: 2}

      assert {:ok, intervals} = RRule.expand(rule, @dtstart, 30, @from, @until)

      assert Enum.map(intervals, & &1.start_at) == [
               ~U[2026-07-13 09:00:00Z],
               ~U[2026-07-14 09:00:00Z]
             ]
    end

    test "weekly rules without BYDAY repeat from DTSTART" do
      assert {:ok, intervals} =
               RRule.expand("FREQ=WEEKLY;COUNT=2", @dtstart, 30, @from, ~U[2026-07-28 00:00:00Z])

      assert Enum.map(intervals, & &1.start_at) == [
               ~U[2026-07-13 09:00:00Z],
               ~U[2026-07-20 09:00:00Z]
             ]
    end

    test "rejects malformed hand-built rules before constructing a stream" do
      assert {:error, {:invalid, :rrule, :interval}} =
               RRule.expand(%RRule{freq: :daily, interval: 0}, @dtstart, 30, @from, @until)

      assert {:error, {:invalid, :rrule, :count}} =
               RRule.expand(%RRule{freq: :daily, count: 0}, @dtstart, 30, @from, @until)

      assert {:error, {:invalid, :rrule, :until}} =
               RRule.expand(%RRule{freq: :daily, until: :invalid}, @dtstart, 30, @from, @until)

      assert {:error, {:invalid, :rrule, :byday}} =
               RRule.expand(%RRule{freq: :weekly, byday: []}, @dtstart, 30, @from, @until)

      assert {:error, {:unsupported, :rrule, :byday}} =
               RRule.expand(%RRule{freq: :daily, byday: [1]}, @dtstart, 30, @from, @until)

      assert {:error, {:unsupported, :rrule, {:freq, :monthly}}} =
               RRule.expand(%RRule{freq: :monthly}, @dtstart, 30, @from, @until)

      assert {:error, {:invalid, :rrule, :byday}} =
               RRule.expand(%RRule{freq: :weekly, byday: [0, 8]}, @dtstart, 30, @from, @until)

      assert {:error, {:invalid, :rrule, :arguments}} =
               RRule.expand(:invalid, @dtstart, 30, @from, @until)

      assert {:error, {:invalid, :rrule, :arguments}} =
               RRule.expand(%RRule{freq: :daily}, @dtstart, 0, @from, @until)
    end

    test "preserves Stockholm wall time across spring-forward and returns UTC" do
      {:ok, dtstart} = DateTime.new(~D[2026-03-28], ~T[09:00:00], "Europe/Stockholm")

      assert {:ok, intervals} =
               RRule.expand(
                 "FREQ=DAILY;COUNT=3",
                 dtstart,
                 30,
                 ~U[2026-03-27 00:00:00Z],
                 ~U[2026-04-01 00:00:00Z]
               )

      assert Enum.map(intervals, & &1.start_at) == [
               ~U[2026-03-28 08:00:00Z],
               ~U[2026-03-29 07:00:00Z],
               ~U[2026-03-30 07:00:00Z]
             ]
    end

    test "uses the first New York fall-back occurrence for an ambiguous recurrence" do
      {:ok, dtstart} = DateTime.new(~D[2026-10-31], ~T[01:30:00], "America/New_York")

      assert {:ok, intervals} =
               RRule.expand(
                 "FREQ=DAILY;COUNT=2",
                 dtstart,
                 30,
                 ~U[2026-10-30 00:00:00Z],
                 ~U[2026-11-03 00:00:00Z]
               )

      assert Enum.map(intervals, & &1.start_at) == [
               ~U[2026-10-31 05:30:00Z],
               ~U[2026-11-01 05:30:00Z]
             ]
    end

    @tag audit_finding: "A08"
    test "skips a Stockholm gap without consuming COUNT" do
      {:ok, dtstart} = DateTime.new(~D[2026-03-28], ~T[02:30:00], "Europe/Stockholm")

      assert {:ok, intervals} =
               RRule.expand(
                 "FREQ=DAILY;COUNT=2",
                 dtstart,
                 30,
                 ~U[2026-03-27 00:00:00Z],
                 ~U[2026-03-31 00:00:00Z]
               )

      assert Enum.map(intervals, & &1.start_at) == [
               ~U[2026-03-28 01:30:00Z],
               ~U[2026-03-30 00:30:00Z]
             ]
    end
  end

  describe "ExBooking.expand_rrule/4" do
    test "validates horizon options and delegates expansion" do
      assert {:ok, [interval]} =
               ExBooking.expand_rrule("FREQ=DAILY;COUNT=1", @dtstart, 30,
                 from: @from,
                 until: @until
               )

      assert interval.start_at == @dtstart
    end
  end

  @tag audit_finding: "A04"
  test "large weekly intervals terminate within a one-day horizon" do
    task =
      Task.async(fn ->
        RRule.expand(
          "FREQ=WEEKLY;INTERVAL=100000000;BYDAY=MO;COUNT=1",
          @dtstart,
          30,
          @from,
          ~U[2026-07-14 00:00:00Z]
        )
      end)

    result = Task.yield(task, 500) || Task.shutdown(task, :brutal_kill)
    assert {:ok, {:ok, [first]}} = result
    assert first.start_at == @dtstart
  end

  @tag audit_finding: "A07"
  test "biweekly BYDAY is anchored to Monday rather than DTSTART weekday" do
    assert {:ok, intervals} =
             RRule.expand(
               "FREQ=WEEKLY;INTERVAL=2;COUNT=4;BYDAY=MO,WE",
               ~U[2026-07-15 09:00:00Z],
               30,
               @from,
               ~U[2026-08-15 00:00:00Z]
             )

    assert Enum.map(intervals, &DateTime.to_date(&1.start_at)) ==
             [~D[2026-07-15], ~D[2026-07-27], ~D[2026-07-29], ~D[2026-08-10]]
  end

  @tag audit_finding: "A08"
  test "COUNT and UNTIL cannot be combined" do
    assert {:error, {:invalid, :rrule, :count_and_until}} =
             RRule.parse("FREQ=DAILY;COUNT=2;UNTIL=20260715T090000Z")

    assert {:error, {:invalid, :rrule, :count_and_until}} =
             RRule.expand(
               %RRule{freq: :daily, count: 2, until: @until},
               @dtstart,
               30,
               @from,
               @until
             )
  end

  @tag audit_finding: "A08"
  test "New York spring gap does not consume COUNT" do
    {:ok, start} = DateTime.new(~D[2026-03-07], ~T[02:30:00], "America/New_York")

    assert {:ok, intervals} =
             RRule.expand(
               "FREQ=DAILY;COUNT=2",
               start,
               30,
               ~U[2026-03-07 00:00:00Z],
               ~U[2026-03-11 00:00:00Z]
             )

    assert Enum.map(intervals, & &1.start_at) ==
             [~U[2026-03-07 07:30:00Z], ~U[2026-03-09 06:30:00Z]]
  end

  @tag audit_finding: "A07"
  property "weekly expansion matches a calendar-day reference with absolute COUNT" do
    check all(
            start_offset <- integer(0..6),
            interval <- integer(1..4),
            day_mask <- integer(1..127),
            count <- integer(1..20),
            horizon_offset <- integer(0..45)
          ) do
      weekdays = for day <- 1..7, rem(div(day_mask, Integer.pow(2, day - 1)), 2) == 1, do: day
      start_date = Date.add(~D[2026-07-13], start_offset)
      dtstart = DateTime.new!(start_date, ~T[09:00:00], "Etc/UTC")
      from = DateTime.add(dtstart, horizon_offset, :day)
      until = DateTime.add(dtstart, 120, :day)
      monday = Date.add(start_date, 1 - Date.day_of_week(start_date))

      expected =
        start_date
        |> Date.range(Date.add(start_date, 119))
        |> Enum.filter(fn date ->
          Date.day_of_week(date) in weekdays and
            rem(div(Date.diff(date, monday), 7), interval) == 0
        end)
        |> Enum.take(count)
        |> Enum.filter(&(Date.compare(&1, DateTime.to_date(from)) != :lt))

      rule = %RRule{freq: :weekly, interval: interval, byday: weekdays, count: count}
      assert {:ok, actual} = RRule.expand(rule, dtstart, 30, from, until)
      assert Enum.map(actual, &DateTime.to_date(&1.start_at)) == expected
    end
  end

  @tag audit_finding: "A08"
  property "daily COUNT counts valid local times across both spring DST gaps" do
    check all(count <- integer(2..9), duration <- integer(1..90)) do
      for {zone, start_date} <- [
            {"Europe/Stockholm", ~D[2026-03-28]},
            {"America/New_York", ~D[2026-03-07]}
          ] do
        dtstart = DateTime.new!(start_date, ~T[02:30:00], zone)
        until = DateTime.add(dtstart, 14, :day)

        assert {:ok, actual} =
                 RRule.expand("FREQ=DAILY;COUNT=#{count}", dtstart, duration, dtstart, until)

        assert length(actual) == count
        starts = Enum.map(actual, & &1.start_at)
        assert length(Enum.uniq(starts)) == count

        for occurrence <- actual do
          local = DateTime.shift_zone!(occurrence.start_at, zone)
          assert DateTime.to_time(local) == ~T[02:30:00]
          assert DateTime.to_date(local) != Date.add(start_date, 1)
          assert DateTime.diff(occurrence.end_at, occurrence.start_at, :second) == duration * 60
        end
      end
    end
  end

  @tag audit_finding: "A04"
  test "sparse weekly rules with and without BYDAY stop at empty horizons without COUNT" do
    for suffix <- ["", ";BYDAY=MO"] do
      task =
        Task.async(fn ->
          RRule.expand(
            "FREQ=WEEKLY;INTERVAL=100000000" <> suffix,
            @dtstart,
            30,
            ~U[2026-07-14 00:00:00Z],
            ~U[2026-07-15 00:00:00Z]
          )
        end)

      result = Task.yield(task, 1000) || Task.shutdown(task, :brutal_kill)
      assert {:ok, {:ok, []}} = result
    end
  end
end
