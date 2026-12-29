# ExBooking

**Deterministic booking logic for Elixir apps.**

[![Hex.pm](https://img.shields.io/hexpm/v/ex_booking.svg)](https://hex.pm/packages/ex_booking)
[![Docs](https://img.shields.io/badge/docs-hexdocs-blue.svg)](https://hexdocs.pm/ex_booking)
[![CI](https://github.com/futhr/ex_booking/actions/workflows/ci.yml/badge.svg)](https://github.com/futhr/ex_booking/actions/workflows/ci.yml)
[![Coverage](https://codecov.io/gh/futhr/ex_booking/branch/main/graph/badge.svg)](https://codecov.io/gh/futhr/ex_booking)
[![License](https://img.shields.io/github/license/futhr/ex_booking.svg)](https://github.com/futhr/ex_booking/blob/main/LICENSE)

[Installation](#installation) ·
[Quick Start](#quick-start) ·
[Livebooks](#livebooks) ·
[What It Does](#what-it-does) ·
[Boundary](#boundary) ·
[Benchmarks](#benchmarks) ·
[Development](#development)

---

Pass ExBooking a schedule, the available resources and a snapshot of existing
bookings. It computes open slots, checks a request against your policies and
selects the resources for a booking. Lifecycle decisions include the events
and ordered actions your application can execute.

Supply `now` when a decision depends on the current time. ExBooking starts no
processes and makes no database or network calls.

## What It Does

| Capability | Purpose |
|------------|---------|
| **Availability assembly** | Expands wall-time rules, applies overrides and blackouts, subtracts buffered busy time, and returns sorted slots. |
| **Daylight saving time** | Availability windows use the first occurrence of an ambiguous time and move gaps forward. Recurrence skips nonexistent local times. |
| **Participant modes** | Supports one-resource, collective, and capacity-aware pool booking. |
| **Request validation** | Reports all conflicts and policy failures instead of stopping at the first one. |
| **Assignment** | Picks resources with deterministic first-available, round-robin, least-recently-booked, weighted, priority, owner-first, and scorer-driven strategies. |
| **Lifecycle decisions** | Emits pure events and ordered intents for confirmation, reservation, release, reschedule, cancellation, expiry, and no-show. |
| **Calendar interop** | Normalizes a narrow dependency-free RRULE, ICS FREEBUSY, and decoded JSCalendar busy-time surface. |

## Installation

```elixir
def deps do
  [
    {:ex_booking, "~> 0.3.2"}
  ]
end
```

ExBooking uses `tz` for timezone conversion. Configure it once in the consumer
application:

```elixir
config :elixir, :time_zone_database, Tz.TimeZoneDatabase
```

The declared Elixir requirement is `~> 1.18`; CI covers Elixir 1.18/OTP 28,
1.19/OTP 28, and 1.20/OTP 29. The runtime dependencies are `tz` and
`nimble_options`. Timezone lookup works without `tz`'s optional Mint/CAStore
HTTP dependencies. Timezone downloading and updates belong to the consumer.

## Quick Start

```elixir
meeting_type = %ExBooking.MeetingType{
  id: "intro_call",
  duration_min: 30,
  slot_interval_min: 15
}

resource = %ExBooking.Resource{id: "resource_1", timezone: "Etc/UTC"}

rule = %ExBooking.AvailabilityRule{
  timezone: "Etc/UTC",
  windows: [
    %{weekday: 1, start_time: ~T[09:00:00], end_time: ~T[17:00:00]},
    %{weekday: 2, start_time: ~T[09:00:00], end_time: ~T[17:00:00]}
  ],
  lead_time_min: 60
}

{:ok, slots} =
  ExBooking.available_slots(meeting_type, [resource], [rule],
    now: ~U[2026-07-08 12:00:00Z],
    from: ~U[2026-07-13 00:00:00Z],
    until: ~U[2026-07-14 23:59:59Z]
  )

request = %ExBooking.Request{
  meeting_type_id: "intro_call",
  invitee_timezone: "America/New_York",
  slot: hd(slots),
  routing_context: %{source: "website"}
}

{:ok, decision} =
  ExBooking.decide(request, meeting_type, [resource], [rule],
    now: ~U[2026-07-08 12:00:00Z]
  )

:ok = decision.status
[%ExBooking.Event{type: :booking_confirmed}] = decision.events
[
  {:calendar_event, :create, payload},
  {:notify, :booking_confirmation, payload},
  {:emit, _event}
] = decision.intents
```

## Livebooks

The Livebook notebooks are executable guides, not extra API reference pages.
Start with the complete tour in your browser:

[![Run in Livebook](https://livebook.dev/badge/v1/blue.svg)](https://livebook.dev/run?url=https%3A%2F%2Fex-booking.hexdocs.pm%2Ftour.livemd)

- **[A Tour of ExBooking](https://livebook.dev/run?url=https%3A%2F%2Fex-booking.hexdocs.pm%2Ftour.livemd)** -
  Explore the whole library in one sitting: search, decide, hold, reschedule, and cancel.
- **[Interval Algebra](https://livebook.dev/run?url=https%3A%2F%2Fex-booking.hexdocs.pm%2Finterval-algebra.livemd)** -
  Learn the half-open temporal math everything else builds on.
- **[Schedules & DST](https://livebook.dev/run?url=https%3A%2F%2Fex-booking.hexdocs.pm%2Fschedules-and-dst.livemd)** -
  Turn wall time into UTC across spring-forward gaps and fall-back folds.
- **[Availability & Slotting](https://livebook.dev/run?url=https%3A%2F%2Fex-booking.hexdocs.pm%2Favailability-and-slotting.livemd)** -
  Work with duration, step, grid alignment, buffers, and participant modes.
- **[Assignment & Policy](https://livebook.dev/run?url=https%3A%2F%2Fex-booking.hexdocs.pm%2Fassignment-and-policy.livemd)** -
  Compare all six strategies, fairness inputs, scorers, and policy predicates.
- **[Lifecycle & Calendar Interop](https://livebook.dev/run?url=https%3A%2F%2Fex-booking.hexdocs.pm%2Flifecycle-and-interop.livemd)** -
  Follow decisions into events, intents, RRULE, ICS, and JSCalendar.

The notebook sources live in
[`notebooks/`](https://github.com/futhr/ex_booking/tree/main/notebooks).

From a local checkout, `livebook server notebooks/tour.livemd` — the setup cell
detects the checkout and installs ExBooking from source, so the notebook always
demonstrates the code you have. The run links above launch the notebooks from
the latest release on [HexDocs](https://hexdocs.pm/ex_booking), where each
notebook page also carries a "Run in Livebook" badge pinned to its release.
They point at the `ex-booking.hexdocs.pm` host directly, because the
`hexdocs.pm/ex_booking` redirect drops the CORS header that Livebook needs to
render a preview.

The test suite executes every example cell and verifies saved outputs.
`mix verify.package` builds and extracts the Hex archive, runs a fresh production
consumer, then executes each distinct notebook setup cell in a separate Elixir
process and verifies the packaged examples. This exercises the local-source setup
branch against the archive; the released-package branch is checked for its version
pin but requires a published release to verify that release's contents.
After changing library behavior, refresh the outputs with:

```bash
mix run scripts/regen_notebook_outputs.exs
```

## Boundary

A decision does not reserve capacity. Revalidate availability and persist the
reservation in one transaction. Your application handles authorization, calendar
sync, notifications and retries.

For `ExBooking.assign/3`, pass only resources that are free for the entire slot.
Use `:one` to pick the highest-ranked resource, `:collective` to return the full
ranking or `:pool` to fill the requested capacity in rank order. See
[Assignment & Policy](notebooks/assignment-and-policy.livemd) for examples.

Pool capacity uses the largest simultaneous seat count during the
buffered meeting. If three people leave at 10:30 and two arrive at
10:30, the peak is three. Move the arrival one microsecond earlier and
the peak becomes five. When checking many slots, ExBooking builds an
occupancy index for each resource in the supplied snapshot. See the
[range proofs and tests](https://github.com/futhr/ex_booking/blob/main/verification/README.md).

To replay a decision, retain the original inputs, including the rules, resource
facts, policies, scorer version and timezone data version. A decision records
the outcome and identifiers, so it cannot reconstruct those inputs on its own.

## Calendar Data

Explicit calendar days need no booking duration or recurrence rule:

```elixir
entry = %ExBooking.DatedOccurrence{on: ~D[2026-10-14], reference: "event-1"}
{:ok, [^entry]} = ExBooking.date_window([entry], ~D[2026-10-01], ~D[2026-10-31])
```

This unreleased addition preserves input order and optional independently
supplied UTC instants. Inclusive date windows validate every admitted entry;
input/output bounds return errors rather than truncated calendars.

The interop modules are intentionally small:

```elixir
{:ok, intervals} =
  ExBooking.expand_rrule("FREQ=WEEKLY;COUNT=4;BYDAY=MO", dtstart, 30,
    from: from,
    until: until
  )

{:ok, busy} = ExBooking.import_ics_free_busy(ics_text)
{:ok, busy} = ExBooking.import_jscalendar_busy(decoded_jscalendar_map)
```

Provider auth, transport, JSON decoding, full recurrence sync, and calendar
writeback belong outside this package.

The unreleased development addition `ExBooking.occurrences/3` takes explicit
`:from`, `:until`, `:time_zone_database` and `:time_zone_basis`. It returns
nominal local time, resolved UTC start and global ordinal without a duration
or horizon clipping. Pages use a query-bound cursor; `:limit` and
`:work_limit` bound output and candidate traversal. Gaps do not consume COUNT.
The consumer owns time-zone data identity, cursor progression and any jobs or
effects; a distant query can return a work-limit error.

Decoded JSCalendar objects use string keys. Configure the JSON decoder to reject
duplicate keys before constructing maps; the kernel cannot detect duplicates
already discarded by a decoder. Calendar duration endpoints must fit years
0000–9999. Consumers remain responsible for bounding input sizes and search
horizons. Returned intervals and events are native Elixir values; this library
does not define a JSON encoder or wire format.

## Benchmarks

The benchmark suite covers interval algebra, schedule expansion, availability,
validation, assignment, lifecycle decisions, and calendar-data normalizers.

```bash
mix bench --smoke   # quick execution check; writes ignored bench/output/smoke.md
mix bench           # full local measurement run
```

The full `mix bench` report is included in HexDocs as the performance page.
Each scenario is checked for a successful result before timing. BK.16 checks a grid
against 500 prebuilt, weighted reservations. Compare the same scenario
on the same machine when evaluating a change. The smoke run leaves the
full report intact.

## Development

```bash
mix setup
mix test
mix check --no-retry
mix docs
mix bench --smoke
```

Quality gates require formatted code, no compiler warnings, strict Credo,
Dialyzer, dependency audit, complete public documentation, generated docs, and
at least 95% test coverage.

## License

ExBooking is released under the MIT License. See [LICENSE](https://github.com/futhr/ex_booking/blob/main/LICENSE).
