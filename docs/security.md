# Security Notes

The server treats dialogue and quest requests from the client as untrusted.

## Protections

- Remote payloads are type-checked.
- Dialogue requests are rate limited per player.
- Quest rewards are granted only by `QuestService`.
- Reward mutations are isolated in `RewardService`.
- Quest completion checks happen on the server.
- Clients cannot submit completed quest state.
- Clients receive display snapshots, not raw saved profiles.

## Production Improvements

- Add server-side distance checks before allowing NPC dialogue.
- Use `UpdateAsync` and session locking for stronger profile saves.
- Add quest prerequisites and repeatability rules.
- Add analytics or structured logs for suspicious remote traffic.
- Add TestEZ coverage for quest rules.
