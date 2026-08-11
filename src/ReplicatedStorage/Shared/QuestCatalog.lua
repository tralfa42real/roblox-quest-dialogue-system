local QuestCatalog = {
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
	},

	clear_training_dummies = {
		DisplayName = "Training Grounds",
		Description = "Defeat 5 training dummies near the village gate.",
		Objectives = {
			{
				Type = "DefeatEnemy",
				EnemyId = "training_dummy",
				Required = 5,
			},
		},
		Rewards = {
			Coins = 150,
			Experience = 40,
		},
	},
}

function QuestCatalog.Get(questId: string)
	return QuestCatalog[questId]
end

function QuestCatalog.Exists(questId: string): boolean
	return QuestCatalog[questId] ~= nil
end

return QuestCatalog

