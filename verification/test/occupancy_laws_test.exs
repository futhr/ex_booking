defmodule ExBooking.Verification.OccupancyLawsTest do
  @moduledoc false
  use ExUnit.Case

  alias ExBooking.Occupancy
  alias ExBooking.Verification.OccupancyLaws

  test "all four range laws hold without assumptions" do
    program = Sequent.Program.new(own: [Occupancy, OccupancyLaws])
    assert {:ok, answers} = Sequent.Check.run(program, [OccupancyLaws], jobs: 1)
    assert length(answers) == 4
    for answer <- answers, do: assert(answer.verdict == :proved, inspect(answer))
  end
end
