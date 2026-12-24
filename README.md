# atto-dungeon.atto

Co-op grid dungeon: a Game process, Scene/Level actors, and Player actors.
Authoritative scene, eventual client views.

## Status

**Proposed / NOT_EXECUTED.** `src/main.atto` is a pure deterministic
reference fixture (no I/O, no actors, no networking). Actor, transport and
persistence layers are specified in `docs/` but not implemented or run.
No performance or guest-execution claim is made.

## The idea

A game is an atto process (runtime instance / root supervisor). Scenes and
levels are actors inside it; each Player is an actor that connects to a
Scene/Level actor. Players send *intents*, never state mutations. The Scene
actor is the single owner of the level's world state: it serializes intents,
validates them, and broadcasts deltas. Clients therefore see eventually
consistent views (5–100 ms of TCP/IP lag), while the scene itself is
strongly ordered. See `docs/CONSISTENCY.md`.

This is deliberately *not* a fourth engine spec: `atto-game-engine.atto`
(ECS/fixed-step), `atto-mmo-server.atto` (world shards) and
`atto-chess-server.atto` (match actor) already cover those layers. This repo
is a playable game that uses the shape end-to-end.

## First executable demo

`src/main.atto`: a 5×5 dungeon, 2 players, 2 loot cells, 1 exit, 1 enemy.
Intents: move N/S/E/W, attack adjacent, pick up, wait. Rules enforced:
adjacent-only moves, no walls/occupied/enemy cells, per-player sequence
numbers (duplicate or out-of-order intents rejected), loot taken exactly
once, win = all loot collected and a player on the exit, lose after 20
ticks. `replay_all()` rebuilds state from the accepted-intent log and must
equal live state. Run: `exercise()` then prints `PASS atto-dungeon`.

## Architecture

- `Game` process — root supervisor; owns Lobby, spawns Scenes.
- `Lobby` actor — creates levels, assigns players, handles cross-level moves.
- `Scene` actor — one per level; owns a `Dungeon`, ticks, validates intents,
  broadcasts snapshot/delta. Bounded mailbox.
- `Player` actor — one per human; session, auth, rate-limit, profile.
  Translates connection ⇄ typed messages; never mutates the world.
- `Connection` actor — TCP/WebSocket frames, disconnect/reconnect resync.

See `docs/ARCHITECTURE.md`, `docs/PROTOCOL.md`, `docs/CONSISTENCY.md`.

## Milestones

1. Pure core fixture (this commit) — deterministic, replay-equivalent.
2. Scene actor wrapping `Dungeon` + bounded mailbox + intent log.
3. Player/Connection actors + Lobby; synthetic clients over loopback.
4. Persistence (event log / snapshot) and reconnect resync.
5. Formal checks (`formal/model.smt2`) and property tests.
6. Real guest execution on pinned backends, then benchmarks.

## Acceptance

- Replay equivalence; rejected intents are atomic (no state change).
- One owner per state field; no double-spend of loot; seq monotonic per player.
- Distinguish planned / implemented / executed / host-only / NOT_EXECUTED.
- Layout: `src/` domain, `tests/` fixtures, `formal/` models, `bench/`
  workloads, `docs/` evidence. See [atto-spec](https://github.com/atto-lang/atto-spec)
  and [POC conformance](https://github.com/atto-poc/atto-poc-conformance).
