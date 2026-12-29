defmodule ExBooking.Verification.OccupancyLaws do
  @moduledoc false

  use Sequent, check: :contracts

  alias ExBooking.Occupancy

  law split(
        first :: integer(),
        width :: pos_integer(),
        at :: integer(),
        a :: non_neg_integer(),
        b :: non_neg_integer()
      ) do
    last = first + width
    tree = {at, max(a, b), a, b}
    before = if first < at, do: a, else: 0
    later = if last > at, do: b, else: 0
    Occupancy.peak(tree, first, last) == max(before, later)
  end

  law weighted_span(
        first :: integer(),
        width :: pos_integer(),
        at :: integer(),
        length :: pos_integer(),
        seats :: pos_integer()
      ) do
    last = first + width
    finish = at + length
    tree = {finish, seats, {at, seats, 0, seats}, 0}
    expected = if max(first, at) < min(last, finish), do: seats, else: 0
    Occupancy.peak(tree, first, last) == expected
  end

  law adjacent(at :: integer(), a :: pos_integer(), b :: pos_integer()) do
    tree = {at, max(a, b), {at - 1, a, 0, a}, {at + 1, b, b, 0}}

    Occupancy.peak(tree, at - 1, at) == a and
      Occupancy.peak(tree, at, at + 1) == b and
      Occupancy.peak(tree, at - 1, at + 1) == max(a, b)
  end

  law interior(at :: integer(), outside :: non_neg_integer(), inside :: non_neg_integer()) do
    high = max(outside, inside)
    branch = {at - 1, high, outside, inside}
    tree = {at, high, {at - 2, high, outside, branch}, {at + 1, high, inside, outside}}

    Occupancy.peak(tree, at - 3, at + 1) == high and
      Occupancy.peak(tree, at - 1, at + 1) == inside
  end
end
