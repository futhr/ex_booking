defmodule ExBooking.Occupancy do
  @moduledoc """
  Peak seat usage across a resource's reservation snapshot.

  Build the index once when checking a grid of slots. Keep it with the
  snapshot it came from. Busy time, policy and buffers belong to
  `ExBooking.Availability`.
  """

  alias ExBooking.Reservation

  @typep tree :: non_neg_integer() | {integer(), non_neg_integer(), tree(), tree()}
  @opaque t :: tree()

  @doc """
  Index validated reservations by the microsecond when their seat usage changes.

  Equal endpoints produce a single change. Two adjacent bookings never
  charge for the same instant.

      iex> ExBooking.Occupancy.index([]) |> ExBooking.Occupancy.peak(0, 1)
      0
  """
  @spec index([Reservation.t()]) :: t()
  def index(reservations) do
    changes =
      reservations
      |> Enum.reduce(%{}, &record/2)
      |> Enum.sort()

    {tree, [], 0} = build(changes, length(changes), 0)
    tree
  end

  @doc """
  Return the largest number of occupied seats in `[from, until)`.

  The bounds are UTC Unix microseconds, with `from < until`.

      iex> start = ~U[1970-01-01 00:00:00Z]
      ...> interval = ExBooking.Interval.new!(start, DateTime.add(start, 1, :second))
      ...> booking = %ExBooking.Reservation{interval: interval, capacity_consumed: 2}
      ...> index = ExBooking.Occupancy.index([booking])
      ...> ExBooking.Occupancy.peak(index, 999_999, 1_000_000)
      2
      iex> ExBooking.Occupancy.peak(index, 1_000_000, 1_000_001)
      0
  """
  @spec peak(t(), integer(), integer()) :: non_neg_integer()
  def peak(tree, from, until) when is_integer(from) and is_integer(until) and from < until,
    do: query(tree, from, until)

  defp record(%{interval: interval, capacity_consumed: seats}, changes)
       when is_integer(seats) and seats > 0 do
    first = DateTime.to_unix(interval.start_at, :microsecond)
    last = DateTime.to_unix(interval.end_at, :microsecond)

    changes
    |> Map.update(first, seats, &(&1 + seats))
    |> Map.update(last, -seats, &(&1 - seats))
  end

  # Consume the sorted changes once, carrying the load into the next span.
  defp build(rest, 0, load) when is_integer(load) and load >= 0, do: {load, rest, load}

  defp build(changes, size, load) do
    half = div(size, 2)
    {left, [{at, delta} | rest], before} = build(changes, half, load)
    {right, tail, after_last} = build(rest, size - half - 1, before + delta)
    peak = max(maximum(left), maximum(right))
    {{at, peak, left, right}, tail, after_last}
  end

  defp maximum({_, peak, _, _}), do: peak
  defp maximum(load), do: load

  # A nil bound means that the query includes this entire side of the
  # subtree. Only the two paths containing the bounds need to be visited.
  defp query(tree, nil, nil), do: maximum(tree)
  defp query(load, _, _) when is_integer(load), do: load

  defp query({at, _, left, right}, from, until) do
    cond do
      until != nil and until <= at -> query(left, from, until)
      from != nil and from >= at -> query(right, from, until)
      true -> max(query(left, from, nil), query(right, nil, until))
    end
  end
end
