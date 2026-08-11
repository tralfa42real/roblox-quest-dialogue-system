local DataStoreService = game:GetService("DataStoreService")

local STORE_NAME = "QuestProfiles_v1"
local AUTOSAVE_SECONDS = 60

local DataService = {}

local store = DataStoreService:GetDataStore(STORE_NAME)
local profiles = {}

local DEFAULT_PROFILE = {
	SchemaVersion = 1,
	Stats = {
		Coins = 0,
		Experience = 0,
	},
	Quests = {
		Active = {},
		Completed = {},
	},
}

local function deepCopy(value)
	if type(value) ~= "table" then
		return value
	end

	local copy = {}
	for key, child in pairs(value) do
		copy[key] = deepCopy(child)
	end

	return copy
end

local function keyFor(player: Player): string
	return `player_{player.UserId}`
end

function DataService:GetProfile(player: Player)
	return profiles[player]
end

function DataService:Load(player: Player)
	local profile
	local success, result = pcall(function()
		return store:GetAsync(keyFor(player))
	end)

	if success and type(result) == "table" then
		profile = result
	else
		profile = deepCopy(DEFAULT_PROFILE)
	end

	profiles[player] = profile
	return profile
end

function DataService:Save(player: Player): boolean
	local profile = profiles[player]
	if profile == nil then
		return false
	end

	local success, err = pcall(function()
		store:SetAsync(keyFor(player), profile)
	end)

	if not success then
		warn(`Failed to save profile for {player.UserId}: {err}`)
	end

	return success
end

function DataService:Release(player: Player)
	self:Save(player)
	profiles[player] = nil
end

function DataService:StartAutosave(playersService: Players)
	task.spawn(function()
		while true do
			task.wait(AUTOSAVE_SECONDS)
			for _, player in ipairs(playersService:GetPlayers()) do
				self:Save(player)
			end
		end
	end)
end

return DataService

