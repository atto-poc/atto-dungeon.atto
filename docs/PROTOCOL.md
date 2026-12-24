# Protocol (proposed, not implemented)

Typed messages between actors. Kinds mirror `Dungeon.apply()` in
`src/main.atto`: 1=N, 2=S, 3=E, 4=W, 5=attack, 6=pickup, 7=wait.

## Client → Connection → Player → Scene

- `Join(levelId, playerId)` — Player asks Lobby for a Scene, then joins it.
- `Intent(playerId, seq, kind)` — seq is per-player, strictly increasing.
- `Leave(playerId)` — voluntary disconnect; Scene keeps state until tick end.

## Scene → Player → Connection → client

- `Snapshot(tick, encode, positions, lootMask, enemyHp)` — on join/reconnect.
- `Delta(tick, acceptedIntent, resultingState)` — after each accepted intent.
- `Rejected(seq, reason)` — duplicate, out-of-order, illegal move, terminal.
- `GameOver(won)` — when `won()` or `lost()` becomes true.

## Rules

- Bounded mailboxes everywhere; a full mailbox drops *deltas* (client
  resyncs via Snapshot), never accepted intents.
- No message carries mutable shared state; all payloads are values.
- Transport is an adapter: loopback synthetic clients first, then
  WebSocket/TCP. The Scene must not know which.
