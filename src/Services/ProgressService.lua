local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local PlayerDataService = require(ServerScriptService.Services.PlayerDataService) -- Dịch vụ quản lý dữ liệu người chơi

local Local = {}
local Shared = {}

function Shared.OnStart()
	Local.SetupSpawnLocations()
end

function Local.SetupSpawnLocations()
	for _, descendant in Workspace.Stages:GetDescendants() do
		if descendant:IsA("SpawnLocation") then
			descendant.Touched:Connect(function(otherPart: BasePart)
				local player = Players:GetPlayerFromCharacter(otherPart.Parent)
				if player then
					-- Kiểm tra xem người chơi đã có Leaderstats chưa, nếu chưa thì tạo mới
					local stage = tonumber(descendant.Parent.Name)
					
					local playerState = PlayerDataService.GetState(player) -- Lấy trạng thái của người chơi từ dịch vụ
					if not playerState then return end
					
					-- Một validation check để đảm bảo người chơi chỉ có thể tiến lên stage kế tiếp, không thể "nhảy cóc" hoặc lùi lại stage cũ.
					local playerState = playerState.stage
					local isNextState = playerState + 1 == stage
					if not isNextState then return end

                    local action: PlayerDataService.UpdateStateAction = {
						type = "UpdateState",
						amount = 1, -- Mặc định tăng stage lên 1
					}
					PlayerDataService.UpdateState(player, action)

                    print(player.Name .. " reached stage " .. stage)
				end
			end)
		end
	end
end

return Shared