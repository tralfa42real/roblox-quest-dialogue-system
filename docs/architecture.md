# Architecture

The system separates static content, server-owned state, and client presentation.

- `QuestCatalog` stores quest definitions.
- `DialogueCatalog` stores NPC dialogue trees.
- `QuestService` owns quest start, progress, completion, and rewards.
- `DataService` owns player profile persistence.
- `ServerBootstrap.server.lua` wires remotes and player lifecycle events.
- `DialogueClient.client.lua` demonstrates how a client can request dialogue and choose a response.

## Runtime Flow

```txt
Client opens NPC
  -> Server returns dialogue node
  -> Client chooses response
  -> Server validates payload
  -> Server executes dialogue action
  -> QuestService updates quest state
  -> Server publishes quest state
```

Quest progress should be advanced by trusted server gameplay events, such as item collection or enemy defeat handlers.

