-- Lightweight behavior checklist for adapting into TestEZ.

return {
	"StartQuest rejects unknown quest ids",
	"StartQuest rejects completed quests",
	"StartQuest rejects already active quests",
	"AddProgress only updates matching objectives",
	"AddProgress caps progress at the objective requirement",
	"CompleteQuest grants rewards once",
	"CompleteQuest moves a quest from Active to Completed",
	"GetSnapshot does not expose raw profile references",
	"QuestProgressed fires when a matching objective changes",
	"QuestCompleted fires after rewards are applied",
}
