local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestCatalog = require(ReplicatedStorage.Shared.QuestCatalog)
local Signal = require(ReplicatedStorage.Shared.Signal)

local QuestService = {}

local dataService = nil
local rewardService = nil

QuestService.QuestStarted = Signal.new()
QuestService.QuestProgressed = Signal.new()
QuestService.QuestCompleted = Signal.new()

local function getQuestState(player: Player)
	local profile = dataService:GetProfile(player)
	assert(profile, "player profile is not loaded")

	profile.Stats = profile.Stats or {
		Coins = 0,
		Experience = 0,
	}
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
			TargetId = objective.ItemId or objective.EnemyId,
			Current = 0,
			Required = objective.Required,
		}
	end

	return progress
end

local function copyProgress(progress)
	local copy = {}

	for index, objective in ipairs(progress) do
		copy[index] = {
			Type = objective.Type,
			TargetId = objective.TargetId,
			Current = objective.Current,
			Required = objective.Required,
		}
	end

	return copy
end

local function isComplete(activeQuest): boolean
	for _, objective in ipairs(activeQuest.Progress) do
		if objective.Current < objective.Required then
			return false
		end
	end

	return true
end

function QuestService:Init(services)
	dataService = services.DataService
	rewardService = services.RewardService
end

function QuestService:GetQuestState(player: Player)
	return getQuestState(player)
end

function QuestService:GetSnapshot(player: Player)
	local profile = dataService:GetProfile(player)
	assert(profile, "player profile is not loaded")

	local quests = getQuestState(player)
	local active = {}
	local completed = {}

	for questId, activeQuest in pairs(quests.Active) do
		local definition = QuestCatalog.Get(questId)
		active[questId] = {
			DisplayName = definition.DisplayName,
			Description = definition.Description,
			StartedAt = activeQuest.StartedAt,
			Progress = copyProgress(activeQuest.Progress),
		}
	end

	for questId, completedQuest in pairs(quests.Completed) do
		completed[questId] = {
			CompletedAt = completedQuest.CompletedAt,
		}
	end

	return {
		Stats = {
			Coins = profile.Stats.Coins,
			Experience = profile.Stats.Experience,
		},
		Active = active,
		Completed = completed,
	}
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

	self.QuestStarted:Fire(player, questId, self:GetSnapshot(player))
	return true, nil
end

function QuestService:AddProgress(player: Player, objectiveType: string, targetId: string, amount: number): boolean
	if amount % 1 ~= 0 or amount <= 0 then
		return false
	end

	local quests = getQuestState(player)
	local changed = false
	local completedQuestIds = {}

	for questId, activeQuest in pairs(quests.Active) do
		local definition = QuestCatalog.Get(questId)

		for index, objective in ipairs(definition.Objectives) do
			local matchesType = objective.Type == objectiveType
			local matchesCollect = objective.ItemId == targetId
			local matchesEnemy = objective.EnemyId == targetId

			if matchesType and (matchesCollect or matchesEnemy) then
				local progress = activeQuest.Progress[index]
				local previous = progress.Current
				progress.Current = math.min(progress.Current + amount, progress.Required)
				changed = changed or progress.Current ~= previous
			end
		end

		if isComplete(activeQuest) then
			table.insert(completedQuestIds, questId)
		end
	end

	for _, questId in ipairs(completedQuestIds) do
		self:CompleteQuest(player, questId)
	end

	if changed then
		self.QuestProgressed:Fire(player, self:GetSnapshot(player))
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

	local stats = rewardService:Grant(player, definition.Rewards)

	quests.Active[questId] = nil
	quests.Completed[questId] = {
		CompletedAt = os.time(),
	}

	self.QuestCompleted:Fire(player, questId, definition.Rewards, stats, self:GetSnapshot(player))
	return true, nil
end

return QuestService
