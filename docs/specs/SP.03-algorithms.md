---
ex_booking:
  id: "SP.03"
  title: "Temporal Availability Algorithms"
  domain: booking
  status: normative
  priority: critical
  created: "2026-07-08"
  updated: "2026-12-29"
  tags: ["interval", "schedule", "availability", "slotting", "policy"]
  depends_on: ["SP.01"]
---

# SP.03 — Temporal Availability Algorithms

This spec maps to these files:

```text
lib/ex_booking/interval.ex
lib/ex_booking/schedule.ex
lib/ex_booking/slotting.ex
lib/ex_booking/availability.ex
lib/ex_booking/policy.ex
```

It does not describe assignment, lifecycle, standards interop, or external
calendar sync. Those live in `SP.04`, `SP.05`, `SP.06`, or consumer repositories.

## `ExBooking.Interval`

All intervals are half-open `[start_at, end_at)` `DateTime`s. Public operations:

| Function | Contract |
|---|---|
| `new/3`, `new!/3` | Build a valid interval where `end_at > start_at`, normalizing endpoints to UTC |
| `validate/1` | Validate a caller-built struct has increasing UTC `DateTime` endpoints |
| `overlaps?/2` | `a.start_at < b.end_at and b.start_at < a.end_at`; touching does not overlap |
| `contains?/2` | `outer.start_at <= inner.start_at and inner.end_at <= outer.end_at` |
| `subtract/2` | Return `a - b` as zero, one, or two intervals |
| `subtract_all/2` | Subtract normalized intervals from many intervals |
| `merge/1` | Sort and coalesce overlapping or touching intervals |
| `clip/2` | Return intersection or `nil` |
| `inflate/3` | Widen by minutes before and after |
| `duration_min/1` | Whole-minute duration |

`subtract/2` preserves the minuend's `kind` and `meta`. `merge/1` returns normal
form: sorted, disjoint, and non-adjacent.

## `ExBooking.Schedule`

`Schedule.expand/3` expands an `ExBooking.AvailabilityRule` over a UTC
`from`/`until` horizon. Weekly windows and overrides are wall time in
`rule.timezone`.

Expansion first validates that the timezone resolves, weekly windows contain an
ISO weekday plus `Time` start/end values, override entries contain a `Date` and
a list of `Time` start/end windows, blackouts are valid UTC intervals, numeric
policy fields and buffers have their documented types, and the horizon is increasing. Failures use
the SP.02 tagged malformed-input vocabulary and never reach timezone conversion
or window expansion.

Wall-time resolution is fixed:

Window times and override dates must also have valid calendar fields. A malformed
time such as hour 25 must be rejected during validation, never discarded as a
collapsed DST window. Only valid windows collapsed by gap resolution may vanish.

```text
DateTime.new(date, time, timezone)
  {:ok, dt}              -> dt
  {:ambiguous, first, _} -> first
  {:gap, _before, after} -> after
```

Cross-midnight windows use the next calendar day when `end_time <= start_time`.
Expanded output is clipped to the horizon and merged.

Overrides replace the regular windows for a date. An override with `windows: []`
removes the whole day. Blackouts are subtracted after expansion.

## `ExBooking.Slotting`

`Slotting.generate_slots/4` emits candidate slots inside one free interval.
`Slotting.generate_all/4` applies the same logic to many intervals.

The grid step is always caller-supplied by the meeting type pipeline:

```text
step = meeting_type.slot_interval_min || meeting_type.duration_min
```

The step is independent of meeting duration. A 30-minute booking on a 15-minute
grid over 09:00-10:00 yields starts at 09:00, 09:15, and 09:30.

Supported alignment:

- `align: :free_start` — default; grid starts at each free interval start.
- `align: :clock` — grid is anchored to UTC clock boundaries and skips any
  partial leading offset inside the free interval. The anchor is an exact
  minute boundary (`second == 0` and `microsecond == {0, 0}`); a free interval
  beginning at `09:07:30` on a 15-minute grid first offers `09:15:00`.

Clock alignment uses midnight UTC on the date containing the free interval's
start as its initial anchor, then advances by exactly `step_min`. It does not
reset at later midnights. For steps that do not divide 1,440 minutes, the phase
therefore moves relative to later midnights: a seven-minute grid starting after
23:57 first offers 00:02, then 00:09. Separate free intervals establish their own
initial anchors. This describes existing behavior; a daily reset would be a
separate public contract decision.

Output is sorted by `start_at` and de-duplicated by start time by callers that
merge resource results.

## `ExBooking.Policy`

`Policy.violations/4` returns all policy failures for a slot/resource/rule/now
combination.

Policy checks:

- **Lead time** — reject when `slot.start_at < now + lead_time_min`.
- **Booking window** — compare slot start date in the rule timezone with
  `now`'s rule-timezone date plus `booking_window_days`.
- **Daily cap** — compare `Resource.daily_booking_counts[local_slot_date]` with
  `max_per_day`. The caller supplies booking-specific counts keyed by date in
  the paired rule timezone. Generic calendar busy intervals and capacity
  reservations are not counted or classified by the kernel.

`Policy.notice_ok/3` is shared by cancellation and reschedule policy checks.
`nil` policy allows the action. `allowed: false` returns `{:error, :not_allowed}`.
Insufficient notice returns `{:error, :min_notice}`.
Lifecycle callers validate the policy shape before invoking this predicate.

## `ExBooking.Availability`

`Availability.assemble/4` is the slot-search pipeline used by
`ExBooking.available_slots/4` and rejected-decision alternatives.

```text
resources + rules are paired positionally
  -> validate meeting fields, resource capacities/timezones, and rule schedules
  -> expand rule windows with Schedule.expand/3
  -> subtract buffer-inflated resource busy intervals
  -> generate slots with Slotting.generate_all/4
  -> filter Policy.violations/4
  -> combine by participant mode
  -> sort deterministically
```

Participant modes:

- `:one` — slots are offered when any resource is eligible.
- `:collective` — slots are offered only where all listed resources are free.
- `:pool` — slots are offered when available seats meet
  `meeting_type.capacity_required`; resource `capacity > 1` contributes remaining
  seats after peak concurrent booking reservations over the buffer-inflated
  request. Only consumption active at the same instant is summed. Any overlapping generic `busy`
  interval blocks the resource's full capacity because it has no partial-seat
  fact. Consumption is clamped at zero remaining capacity.

Collective free-time intersection operates on normalized, sorted interval sets
with a two-pointer walk. It advances the interval whose end occurs first (both
when equal), clips overlaps with the left interval's metadata semantics, and
merges the result defensively. For sets of sizes `A` and `B`, each pairwise
intersection is `O(A + B)`, never a Cartesian `O(A * B)` expansion.

`Availability.validate/5` and `Availability.eligible/5` check a requested slot.
They return every failing reason rather than stopping at the first failure.
Conflict detection inflates the requested slot by effective buffers and checks
for overlap with resource busy intervals and booking reservation intervals. In
`:pool` mode, reservation overlaps consume seats rather than becoming binary
conflicts; generic busy overlaps remain full conflicts.

Requested-slot validation uses this exact order:

```text
1. The public entry path validates request identity, interval, exact duration, options,
   strategy, and horizon as malformed-input checks (SP.02/SP.04).
2. Pair each resource with its rule positionally.
3. Expand each rule over the requested slot horizon, including overrides and
   blackout subtraction. A resource is offerable only when one resulting
   interval contains the whole requested slot.
4. For offerable resources, apply buffer-inflated busy conflicts and every
   policy violation.
5. Combine eligibility with :one, :collective, or :pool semantics, preserving
   all deterministic reasons.
```

A slot that is free of busy conflicts but is not wholly contained in expanded
offerability is unavailable and contributes
`{:outside_window, local_start_date}`. Checking only conflicts and policies is
insufficient. The local date is the slot start converted to the paired rule's
timezone. Structural failures from step 1 return `{:error, {:invalid, ...}}`
instead of becoming reasons.

Reason ordering is part of determinism: resource order and the order of reasons
within each resource are preserved. Implementations may accumulate in reverse
and reverse once, but must not use repeated list append or otherwise make large
candidate pools quadratic.

## Deterministic Ordering

The availability pipeline sorts slots ascending by `start_at`. Where resources
are later assigned, `SP.04` supplies the final resource-id tie-break. No function
reads the clock; every time-relative decision uses caller-supplied `now`.

## Collective resource preferences

For collective meetings every supplied resource is required. Preferred resource
ids do not narrow that list; consumers define the required group before calling
the kernel. For one-resource and pool meetings, preferences restrict eligibility.

## Lead-time precision

Lead time compares exact microsecond instants. Any positive shortfall rejects
the slot; the reported positive minutes short is the ceiling of that shortfall
divided by 60,000,000 microseconds.

## Instant identity

Slot deduplication keys use UTC microseconds, independently of the DateTime
display precision. Stable first occurrence metadata/representation wins.
Alternative distance also uses microseconds, with earlier instant as tie-break.

## Closed-date override boundaries

An override with `windows: []` removes its entire local calendar date,
including spillover from the previous day. Its exclusion is the interval from
local midnight to the next local midnight using the schedule DST resolution
policy, so closed dates may span 23 or 25 elapsed hours. If duplicate override
dates are supplied, the first entry wins consistently with window replacement.

## Normalized set subtraction

`subtract_all/2` first merges both operands. Overlapping minuends use merge
metadata semantics (earliest start, stable input order for ties). A two-pointer
walk then returns sorted, disjoint, non-adjacent remainders without rescanning
previous cuts. Sorting costs O(A log A + B log B); the normalized walk costs
O(A + B + output size). Metadata on each remainder comes from its merged minuend.

## Peak concurrent pool consumption

Resource capacity represents interchangeable seats within a fixed resource.
For each buffer-inflated request subtract the largest simultaneous sum
of occupied seats and clamp the remainder to zero. A generic busy
interval blocks every seat. One request may clip reservations to its
bounds and sweep signed deltas, with ends before starts at a tie.

When testing many slots, build an occupancy index once per resource
from the validated snapshot. Combine every change at the same UTC
microsecond. A leaf holds the load between consecutive changes. At a
split the left side ends just before the change and the right includes
the new load. The maximum over both sides is reusable only when the
query contains that entire subtree. Never carry the index into a later
snapshot. Index a busy interval as consuming the full resource capacity.
A nonempty interval ending exactly at the split visits only
the left side. One starting there visits only the right.

Identical offerable windows need only generate one candidate grid.
Every resource still contributes independently. Validate the complete
snapshot before searching. When filtering candidate slots, stop adding
seats once the requirement is met because each contribution is
nonnegative. Eligibility and assignment still need all resources.

The lower-level `ExBooking.Occupancy.index/1` takes validated reservations.
Use `ExBooking.Occupancy.peak/3` with that opaque index and two Unix
microsecond integers in increasing order. The empty snapshot has peak
zero. Both functions require these preconditions. The facade remains
responsible for validating caller data and returning tagged errors.

Assignment chooses resources that each retain their allocated capacity throughout
the entire interval; the kernel does not migrate an allocation between resources.
