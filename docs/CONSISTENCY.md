# Consistency model

## The correction to "games are eventually consistent"

TCP/IP lag (5–100 ms) makes *client views* eventually consistent. It does
not make the world eventually consistent. If two actors both own a loot
cell, both can take it. So:

- **Inside a Scene:** strongly ordered. The Scene actor serializes intents
  in mailbox arrival order; `apply()` is atomic (rejected intents change
  nothing). This is the source of truth.
- **At the edge:** eventually consistent. Clients render the last snapshot
  or delta they received, predict locally if desired, and converge on the
  next delta. Stale views are expected; duplicate application is not.

## Ordering and idempotency

- Each Player has a sequence number. The Scene accepts only
  `seq == lastSeq + 1`; duplicates and out-of-order intents are rejected.
  A retried intent after a 100 ms timeout therefore applies at most once.
- The Scene appends every accepted intent to its log. `replay_all()`
  rebuilds state from the log; snapshot + suffix must equal full replay.
- Reconnect: client sends `lastSeenTick`; Scene replies with a snapshot
  (or deltas since that tick), never a full history replay by default.

## What eventual consistency is *for* here

- Rendering/interpolation of other players' positions.
- Chat, presence, leaderboards (non-contested, last-writer-wins is fine).
- Async profile updates between levels.

## What it must never cover

- Loot, combat outcomes, win/lose, occupancy. These are contested and
  decided only by the Scene, in order.
