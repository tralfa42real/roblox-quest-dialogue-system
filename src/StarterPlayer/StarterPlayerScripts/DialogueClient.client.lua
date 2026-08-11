local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:WaitForChild("QuestDialogueRemotes")
local requestDialogue = remotes:WaitForChild("RequestDialogue")
local chooseResponse = remotes:WaitForChild("ChooseResponse")
local questStateUpdated = remotes:WaitForChild("QuestStateUpdated")

local function renderDialogue(dialogue)
	if dialogue == nil then
		warn("Dialogue not found")
		return
	end

	print(`{dialogue.Name}: {dialogue.Node.Text}`)

	for index, response in ipairs(dialogue.Node.Responses) do
		print(`{index}. {response.Text}`)
	end
end

local function openNpcDialogue(npcId: string)
	local dialogue = requestDialogue:InvokeServer(npcId)
	renderDialogue(dialogue)
	return dialogue
end

questStateUpdated.OnClientEvent:Connect(function(questState)
	print("Quest state updated", questState)
end)

local dialogue = openNpcDialogue("carpenter")

task.delay(2, function()
	if dialogue then
		chooseResponse:FireServer({
			NpcId = dialogue.NpcId,
			NodeId = dialogue.NodeId,
			ResponseIndex = 1,
		})
	end
end)

