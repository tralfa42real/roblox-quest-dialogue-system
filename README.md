# Roblox Quest Dialogue System

A modular Roblox Luau quest and NPC dialogue system built around server-authoritative quest progress, reusable quest definitions, and simple client dialogue rendering.

The project is structured for Rojo, so the code can be reviewed on GitHub and synced into Roblox Studio.

## Features

- Quest definitions stored as shared data
- NPC dialogue trees with response options
- Server-controlled quest start, progress, completion, and rewards
- RemoteEvent validation for client requests
- Per-player request rate limiting
- DataStore-backed quest progress
- Reward service separated from quest rules
- Quest snapshots safe for client display
- Example NPC interaction client
- Architecture and security notes

## Project Structure

```txt
src/
  ReplicatedStorage/
    Shared/
      DialogueCatalog.lua
      QuestCatalog.lua
      Signal.lua
      Net/
        RateLimiter.lua
        RemoteValidator.lua
  ServerScriptService/
    Services/
      DataService.lua
      QuestService.lua
      RewardService.lua
    ServerBootstrap.server.lua
  StarterPlayer/
    StarterPlayerScripts/
      DialogueClient.client.lua
docs/
  architecture.md
  security.md
tests/
  QuestService.spec.lua
```

## Setup

```sh
rojo serve
```

Then connect from Roblox Studio with the Rojo plugin.

## Quest Definition Example

```lua
gather_wood = {
	DisplayName = "Gather Wood",
	Description = "Collect 10 pieces of wood for the village carpenter.",
	Objectives = {
		{
			Type = "CollectItem",
			ItemId = "wood",
			Required = 10,
		},
	},
	Rewards = {
		Coins = 100,
		Experience = 25,
	},
}
```

## Design

The client can ask to start a quest or advance dialogue, but quest state is changed only on the server. This keeps reward logic, objective progress, and completion checks protected from client-side tampering.

Quest state is exposed to clients through snapshots instead of direct profile tables. Gameplay systems should call `QuestService:AddProgress()` from trusted server events such as item collection, enemy defeat, zone entry, or tutorial steps.

```lua
QuestService:AddProgress(player, "DefeatEnemy", "training_dummy", 1)
QuestService:AddProgress(player, "CollectItem", "wood", 3)
```
