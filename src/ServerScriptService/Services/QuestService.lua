local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestCatalog = require(ReplicatedStorage.Shared.QuestCatalog)

local QuestService = {}

local dataService = nil

local function getQuestState(player: Player)
	local profile = dataService:GetProfile(player)
	assert(profile, "player profile is not loaded")

	profile.Quests = profile.Quests or { Active = {}, Completed = {} }
	profile.Quests.Active = profile.Quests.Active or {}
	profile.Quests.Completed = profile.Quests.Completed or {}

	return profile.Quests
end

local function buildProgress(quest)
	local progress = {}

	for index, objective in ipairs(quest.Objectives) do
		progress[index] = {
			Type = objective.Type,
			Current = 0,
			Required = objective.Required,
		}
	end

	return progress
end

local function isComplete(activeQuest): boolean
	for _, objective in ipairs(activeQuest.Progress) do
		if objective.Current < objective.Required then
			return false
		end
	end

	return true
end

function QuestService:Init(service)
	dataService = service
end

function QuestService:GetQuestState(player: Player)
	return getQuestState(player)
end

function QuestService:StartQuest(player: Player, questId: string): (boolean, string?)
	if not QuestCatalog.Exists(questId) then
		return false, "unknown quest"
	end

	local quests = getQuestState(player)
	if quests.Completed[questId] then
		return false, "quest already completed"
	end

	if quests.Active[questId] then
		return false, "quest already active"
	end

	local definition = QuestCatalog.Get(questId)
	quests.Active[questId] = {
		StartedAt = os.time(),
		Progress = buildProgress(definition),
	}

	return true, nil
end

function QuestService:AddProgress(player: Player, objectiveType: string, targetId: string, amount: number): boolean
	if amount % 1 ~= 0 or amount <= 0 then
		return false
	end

	local quests = getQuestState(player)
	local changed = false

	for questId, activeQuest in pairs(quests.Active) do
		local definition = QuestCatalog.Get(questId)

		for index, objective in ipairs(definition.Objectives) do
			local matchesType = objective.Type == objectiveType
			local matchesCollect = objective.ItemId == targetId
			local matchesEnemy = objective.EnemyId == targetId

			if matchesType and (matchesCollect or matchesEnemy) then
				local progress = activeQuest.Progress[index]
				progress.Current = math.min(progress.Current + amount, progress.Required)
				changed = true
			end
		end

		if isComplete(activeQuest) then
			self:CompleteQuest(player, questId)
		end
	end

	return changed
end

function QuestService:CompleteQuest(player: Player, questId: string): (boolean, string?)
	local quests = getQuestState(player)
	local activeQuest = quests.Active[questId]

	if activeQuest == nil then
		return false, "quest is not active"
	end

	if not isComplete(activeQuest) then
		return false, "quest objectives are incomplete"
	end

	local profile = dataService:GetProfile(player)
	local definition = QuestCatalog.Get(questId)

	profile.Stats.Coins += definition.Rewards.Coins or 0
	profile.Stats.Experience += definition.Rewards.Experience or 0

	quests.Active[questId] = nil
	quests.Completed[questId] = {
		CompletedAt = os.time(),
	}

	return true, nil
end

return QuestService

