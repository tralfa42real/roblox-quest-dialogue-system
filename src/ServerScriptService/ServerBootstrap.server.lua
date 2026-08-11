local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local services = script.Parent.Services

local DataService = require(services.DataService)
local QuestService = require(services.QuestService)
local DialogueCatalog = require(ReplicatedStorage.Shared.DialogueCatalog)
local RateLimiter = require(ReplicatedStorage.Shared.Net.RateLimiter)
local RemoteValidator = require(ReplicatedStorage.Shared.Net.RemoteValidator)

local remotesFolder = Instance.new("Folder")
remotesFolder.Name = "QuestDialogueRemotes"
remotesFolder.Parent = ReplicatedStorage

local requestDialogue = Instance.new("RemoteFunction")
requestDialogue.Name = "RequestDialogue"
requestDialogue.Parent = remotesFolder

local chooseResponse = Instance.new("RemoteEvent")
chooseResponse.Name = "ChooseResponse"
chooseResponse.Parent = remotesFolder

local questStateUpdated = Instance.new("RemoteEvent")
questStateUpdated.Name = "QuestStateUpdated"
questStateUpdated.Parent = remotesFolder

local dialogueLimiter = RateLimiter.new(12, 10)

QuestService:Init(DataService)
DataService:StartAutosave(Players)

local function publishQuestState(player: Player)
	questStateUpdated:FireClient(player, QuestService:GetQuestState(player))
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
		QuestState = QuestService:GetQuestState(player),
	}
end

chooseResponse.OnServerEvent:Connect(function(player, payload)
	if not dialogueLimiter:Check(player.UserId) then
		return
	end

	local ok = RemoteValidator.Validate(payload, {
		NpcId = "string",
		NodeId = "string",
		ResponseIndex = "number",
	})

	if not ok or payload.ResponseIndex % 1 ~= 0 then
		return
	end

	local node = DialogueCatalog.GetNode(payload.NpcId, payload.NodeId)
	if node == nil then
		return
	end

	local response = node.Responses[payload.ResponseIndex]
	if response == nil then
		return
	end

	if response.Action and response.Action.Type == "StartQuest" then
		QuestService:StartQuest(player, response.Action.QuestId)
		publishQuestState(player)
	end
end)

