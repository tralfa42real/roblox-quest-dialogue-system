local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local services = script.Parent.Services

local DataService = require(services.DataService)
local QuestService = require(services.QuestService)
local RewardService = require(services.RewardService)
local DialogueCatalog = require(ReplicatedStorage.Shared.DialogueCatalog)
local RateLimiter = require(ReplicatedStorage.Shared.Net.RateLimiter)
local RemoteValidator = require(ReplicatedStorage.Shared.Net.RemoteValidator)

local remotesFolder = Instance.new("Folder")
remotesFolder.Name = "QuestDialogueRemotes"
remotesFolder.Parent = ReplicatedStorage

local requestDialogue = Instance.new("RemoteFunction")
requestDialogue.Name = "RequestDialogue"
requestDialogue.Parent = remotesFolder

local chooseResponse = Instance.new("RemoteFunction")
chooseResponse.Name = "ChooseResponse"
chooseResponse.Parent = remotesFolder

local questStateUpdated = Instance.new("RemoteEvent")
questStateUpdated.Name = "QuestStateUpdated"
questStateUpdated.Parent = remotesFolder

local dialogueLimiter = RateLimiter.new(12, 10)

RewardService:Init(DataService)
QuestService:Init({
	DataService = DataService,
	RewardService = RewardService,
})
DataService:StartAutosave(Players)

local function publishQuestState(player: Player)
	questStateUpdated:FireClient(player, QuestService:GetSnapshot(player))
end

Players.PlayerAdded:Connect(function(player)
	DataService:Load(player)
	publishQuestState(player)
end)

Players.PlayerRemoving:Connect(function(player)
	DataService:Release(player)
	dialogueLimiter:Reset(player.UserId)
end)

requestDialogue.OnServerInvoke = function(player, npcId)
	if type(npcId) ~= "string" then
		return nil
	end

	local dialogue = DialogueCatalog.Get(npcId)
	if dialogue == nil then
		return nil
	end

	return {
		NpcId = npcId,
		Name = dialogue.Name,
		NodeId = dialogue.Root,
		Node = DialogueCatalog.GetNode(npcId, dialogue.Root),
		QuestState = QuestService:GetSnapshot(player),
	}
end

chooseResponse.OnServerInvoke = function(player, payload)
	if not dialogueLimiter:Check(player.UserId) then
		return {
			Ok = false,
			Reason = "rate limited",
		}
	end

	local ok = RemoteValidator.Validate(payload, {
		NpcId = "string",
		NodeId = "string",
		ResponseIndex = "number",
	})

	if not ok or payload.ResponseIndex % 1 ~= 0 then
		return {
			Ok = false,
			Reason = "invalid payload",
		}
	end

	local node = DialogueCatalog.GetNode(payload.NpcId, payload.NodeId)
	if node == nil then
		return {
			Ok = false,
			Reason = "unknown dialogue node",
		}
	end

	local response = node.Responses[payload.ResponseIndex]
	if response == nil then
		return {
			Ok = false,
			Reason = "unknown response",
		}
	end

	if response.Action and response.Action.Type == "StartQuest" then
		local started, reason = QuestService:StartQuest(player, response.Action.QuestId)
		publishQuestState(player)
		return {
			Ok = started,
			Reason = reason,
			Next = response.Next,
		}
	end

	return {
		Ok = true,
		Next = response.Next,
	}
end

QuestService.QuestProgressed:Connect(publishQuestState)
QuestService.QuestCompleted:Connect(function(player)
	publishQuestState(player)
end)
