local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ServerScriptService = game:GetService("ServerScriptService")

local PlayerDataService = require(ServerScriptService.Services.PlayerDataService) -- Dịch vụ quản lý dữ liệu người chơi

local Local = {}
local Shared = {}

function Shared.OnStart()
	print("Respawn Service Initialized")

	-- Kết nối sự kiện PlayerAdded để xử lý khi người chơi mới tham gia
	PlayerDataService.ProfileLoaded.Event:Connect(function(player: Player, profileData) 
		Shared.RespawnPlayer(player)

		player.CharacterAdded:Connect(function()
			Shared.RespawnPlayer(player)
		end) 
	end)
	
	-- Players.PlayerAdded:Connect(function(player: Players) 
	-- 	Shared.RespawnPlayer(player)

	-- 	player.CharacterAdded:Connect(function()
	-- 		Shared.RespawnPlayer(player)
	-- 	end) 
	-- end)

	for _, player in Players:GetPlayers() do
		Shared.RespawnPlayer(player)

		player.CharacterAdded:Connect(function()
			Shared.RespawnPlayer(player)
		end)
	end
end

function Shared.RespawnPlayer(player: Player)
	-- local leaderstats = player:FindFirstChild("leaderstats")
	-- if not leaderstats then return end

	local playerState = PlayerDataService.GetState(player) -- Lấy trạng thái của người chơi từ dịch vụ PlayerDataService
	if not playerState then
		warn("No player state found for:", player.Name)
		return
	end

	local stage: number = playerState.stage -- Lấy stage từ trạng thái của người chơi
	local spawnLocation = Workspace.Stages[stage].SpawnLocation
	if not spawnLocation then
		warn("No spawn location found for stage: " .. stage)
		return
	end

	player:RequestStreamAroundAsync(spawnLocation.Position)

	local character = player.Character
	if character then 
		character:PivotTo(spawnLocation.CFrame)
	end
end

return Shared