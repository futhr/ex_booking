# How many seats are occupied?

Can three more people stay in a six-seat room from 10:00 to 11:00?
If three people leave at 10:30 and two others arrive at 10:30, yes.
Move the arrival one microsecond earlier and the groups overlap.
For that instant only one seat is free. Try it in the
[assignment notebook](../notebooks/assignment-and-policy.livemd#when-can-three-more-people-join).

[Pool availability](../docs/specs/SP.03-algorithms.md#peak-concurrent-pool-consumption)
indexes the number of seats in use between changes. At each split,
the right side starts at the split time. A search can use a cached
maximum for a whole subtree. When the request cuts through a subtree,
the maximum might lie outside the request.

## What the checks establish

| Check | Question | Scope |
|---|---|---|
| [Sequent](lib/occupancy_laws.ex) | Does the compiled Elixir lookup take the right side at a tie and respect a partial range? | Four tree shapes with arbitrary integer times and seat counts in the declared domains. |
| [Lean](Occupancy.lean) | For every nonempty query inside the horizon, is the answer at least the load at every instant, and is that load actually attained? | Every finite tree with ordered splits and correct caches. The theorem concerns the mathematical model. |
| [StreamData](../test/ex_booking/occupancy_test.exs) | Does the builder produce the right peaks, and do the grid and single-request checks agree? | Generated schedules, including reversed inputs, buffers, busy time and distinct resources sharing a grid. |

The construction test counts seats at the request start and at every
reservation start inside it. Those are the only places the count can
increase. That oracle needs no tree and no sorting. The Lean proof
compares against the load at a single instant, which reads no cached
maximum. In the proof, a missing bound means the lookup has reached
that edge of the current subtree. The two Boolean flags record this fact.

The model assumes a valid index. The tests exercise construction on the
BEAM. None of these checks proves that the model and the Elixir program
agree for every possible input. Database writers still need to serialize
conflicting changes and revalidate the current snapshot before committing.

## Reproduce the checks

Run the generated schedules from the repository root with `mix test --seed 23
test/ex_booking/occupancy_test.exs test/ex_booking/occupancy_grid_test.exs`.
Then run the separate project with [Lean 4.36.0](https://github.com/leanprover/lean4/releases/tag/v4.36.0)
and its bundled checkers on `PATH`.

```sh
cd verification
export MIX_ENV=test
mix deps.get --check-locked
mix hex.audit
mix format --check-formatted
mix compile --warnings-as-errors
mix sequent.setup
mix test --seed 23
elixir check_peak.exs
```

Mix compiles the original [lookup](../lib/ex_booking/occupancy.ex) directly.
All four source laws must return `proved`. The Lean script checks the
theorem's axiom list, exports it and its dependencies, then runs the five
bundled external checkers on the same export. These tools run in the
[proof job](../.github/workflows/ci.yml) and stay out of the Hex package.
