# Architecture

## Hierarchy

```
Game process (atto runtime instance / root supervisor)
├── Lobby actor
├── Scene actor (one per level) ── owns one Dungeon
├── Player actor (one per human)
└── Connection actor (one per TCP/WebSocket session)
```

## Ownership (exactly one owner per field)

| State | Owner | Notes |
|---|---|---|
| Positions, lootMask, enemyHp, tick, intent log | Scene | In play only |
| Profile, inventory, auth | Player | Survives scene unload |
| Session, frame encoding | Connection | Reconnectable |
| Level roster, matchmaking | Lobby | Cross-level coordination only |

No actor reads another actor's mutable state. All interaction is typed
messages over bounded mailboxes.

## Message flow

```
client ──frame──> Connection ──Intent(player, seq, kind)──> Player
Player ──Intent──> Scene ──validate/apply──> Delta/Snapshot ──> Player ──> client
```

Player actors validate shape, rate-limit, and attach the player's identity;
the Scene is the only actor that may change world state. A slow or
disconnecting player cannot block the Scene; a crashed Scene does not take
profiles with it.

## Scaling

Scenes are sharded by level/zone. Interest management (only send deltas for
visible cells) and a 10–20 Hz authoritative tick keep mailboxes bounded.
Cross-scene moves go through the Lobby (saga: leave old scene, then join new
one), never through shared state.

## What is not here yet

Actor runtime wiring, transport, persistence, rendering, NPC actors.
`src/main.atto` is the pure core the Scene actor will wrap.
