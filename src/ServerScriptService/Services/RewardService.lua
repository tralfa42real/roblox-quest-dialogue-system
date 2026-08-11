local RewardService = {}

local dataService = nil

function RewardService:Init(service)
	dataService = service
end

function RewardService:Grant(player: Player, rewards)
	local profile = dataService:GetProfile(player)
	assert(profile, "player profile is not loaded")

	profile.Stats = profile.Stats or {
		Coins = 0,
		Experience = 0,
	}

	profile.Stats.Coins += rewards.Coins or 0
	profile.Stats.Experience += rewards.Experience or 0

	return {
		Coins = profile.Stats.Coins,
		Experience = profile.Stats.Experience,
	}
end

return RewardService

