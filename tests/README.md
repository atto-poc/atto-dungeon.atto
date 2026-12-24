# Tests

The executable fixture is `exercise()` in `src/main.atto`: scripted win,
duplicate/out-of-order rejection, wall rejection, double-pickup rejection,
and replay-equals-live checks. It runs as part of `main()` and prints
`PASS atto-dungeon`.

No actor, transport, or persistence tests exist yet — those arrive with
milestones 2–4 in the root README. Do not add host-only substitutes and
call them guest tests.
