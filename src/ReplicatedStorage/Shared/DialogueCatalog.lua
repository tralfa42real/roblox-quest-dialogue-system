local DialogueCatalog = {
	carpenter = {
		Name = "Carpenter",
		Root = "intro",
		Nodes = {
			intro = {
				Text = "I need wood to repair the bridge. Can you help?",
				Responses = {
					{
						Text = "I can help.",
						Action = {
							Type = "StartQuest",
							QuestId = "gather_wood",
						},
						Next = "accepted",
					},
					{
						Text = "Not right now.",
						Next = "bye",
					},
				},
			},
			accepted = {
				Text = "Bring me 10 pieces of wood and I will pay you.",
				Responses = {},
			},
			bye = {
				Text = "Come back if you change your mind.",
				Responses = {},
			},
		},
	},

	trainer = {
		Name = "Trainer",
		Root = "intro",
		Nodes = {
			intro = {
				Text = "Want to test your combat basics?",
				Responses = {
					{
						Text = "Start training.",
						Action = {
							Type = "StartQuest",
							QuestId = "clear_training_dummies",
						},
						Next = "accepted",
					},
				},
			},
			accepted = {
				Text = "Defeat 5 dummies and return stronger.",
				Responses = {},
			},
		},
	},
}

function DialogueCatalog.Get(npcId: string)
	return DialogueCatalog[npcId]
end

function DialogueCatalog.GetNode(npcId: string, nodeId: string)
	local dialogue = DialogueCatalog[npcId]
	if dialogue == nil then
		return nil
	end

	return dialogue.Nodes[nodeId]
end

return DialogueCatalog

