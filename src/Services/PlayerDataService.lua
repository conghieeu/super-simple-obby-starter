local Players = game:GetService("Players") -- Dịch vụ người chơi, nơi quản lý tất cả người chơi trong trò chơi
local ReplicatedStorage = game:GetService("ReplicatedStorage") -- Dịch vụ lưu trữ dữ liệu người chơi, nơi chứa dữ liệu người chơi
local RunService = game:GetService("RunService") -- Dịch vụ người chơi, nơi quản lý dữ liệu người chơi
local ServerScriptService = game:GetService("ServerScriptService") -- Dịch vụ người chơi

local ProfileService = require(ServerScriptService.Libs.ProfileService) -- Thư viện ProfileService để quản lý dữ liệu người chơi
local DataTemplate = require(ReplicatedStorage.Data.PlayerData) -- Mẫu dữ liệu người chơi
local UpdateState = require(ReplicatedStorage.Functions.UpdateState) -- Mô-đun để cập nhật trạng thái người chơi

export type UpdateStateAction = UpdateState.UpdateStateAction -- Kiểu dữ liệu cho hành động cập nhật trạng thái người chơi

-- Đặt tên DataStore cho môi trường sản xuất
local DATASTORE_NAME = "Production" -- DO NOT CHANGE THIS

-- Nếu đang chạy trong Studio, sử dụng DataStore khác để tránh xung đột
if RunService:IsStudio() then
	DATASTORE_NAME = "Testing"
end

-- Khởi tạo ProfileStore với DataTemplate
local ProfileStore = ProfileService.GetProfileStore(DATASTORE_NAME, DataTemplate.PLAYER_DATA)

-- Kiểu dữ liệu cho ProfileService
local Profiles: { [Player] : ProfileService.Profile<DataTemplate.PlayerData> } = {}

local Local = {}
local Shared = {}

Shared.ProfileLoaded = Instance.new("BindableEvent") -- Sự kiện để thông báo khi profile đã được tải

-- Khởi tạo Profiles
function Shared.OnStart()
	print("Player Data Service") 
	-- Kết nối sự kiện PlayerAdded để tạo Leaderstats cho người chơi mới
	Players.PlayerAdded:Connect(Local.CreateProfile)
	-- Kết nối sự kiện PlayerRemoving để xóa profile khi người chơi rời khỏi trò chơi
	Players.PlayerRemoving:Connect(Local.RemoveProfile) 

	-- Lặp qua tất cả người chơi hiện tại và tạo Leaderstats cho họ
	for _, player in Players:GetPlayers() do 
		Local.CreateLeaderstats(player)
	end
end

-- Cập nhật trạng thái của người chơi trong profile
function Shared.UpdateState(player: Player, action: UpdateState.UpdateStateAction)
	local profile = Profiles[player] -- Lấy profile của người chơi
	if not profile then return end
	
	--  xử lý các hành động khác nhau dựa trên loại action
	if action.type == "UpdateState" then
		player.leaderstats.Stage.Value += action.amount
	elseif action.type == "UpdateDeaths" then
		player.leaderstats.Deaths.Value += action.amount
	else
		print("Unknown action type:", action.type) -- In ra thông báo nếu action không hợp lệ
		return
	end

	-- Kiểm tra xem profile có dữ liệu không
	UpdateState(profile.Data, action)
end

-- Lấy trạng thái của người chơi từ profile
function Shared.GetState(player: Player)
	local profile = Profiles[player] -- Lấy profile của người chơi
	if not profile then
		return nil -- Nếu không có profile, trả về nil
	end

	-- Trả về dữ liệu của profile
	return {
		stage = profile.Data.stage,
		deaths = profile.Data.deaths, 
	}
end

-- Tạo Leaderstats cho người chơi
function Local.CreateLeaderstats(player:Players)
	local state = Shared.GetState(player) -- Lấy trạng thái của người chơi từ profile
	if not state then
		print("No state found for player:", player.Name)
		return -- Nếu không có trạng thái, không tạo Leaderstats
	end

	-- Tạo Leaderstats cho người chơi mới
	local leaderstats = Instance.new("Folder", player)
	leaderstats.Name = "leaderstats"
	
	-- Tạo giá trị Stage cho Leaderstats
	local stage = Instance.new("NumberValue", leaderstats)
	stage.Name = "Stage"
	stage.Value = state.stage -- Gán giá trị Stage từ trạng thái của người chơi

	local deaths = Instance.new("NumberValue", leaderstats)
	deaths.Name = "Deaths"
	deaths.Value = state.deaths -- Gán giá trị Deaths từ trạng thái của người chơi
end

function Local.CreateProfile(player: Player)
	local userId = player.UserId -- 41231231
	local profileKey = '{userId}_Data' -- "41231231_Data"
	local profile = ProfileStore:LoadProfileAsync(profileKey) -- Tải profile từ DataStore

	-- Nếu profile đã tồn tại, lưu nó vào danh sách Profiles
	if not profile then  
		player:Kick("Failed to load profile data.")
	end

	-- Nếu profile không tồn tại, tạo một profile mới với dữ liệu mặc định
	profile:ListenToRelease(function()
		if Profiles[player] then -- Nếu profile đã được tạo, xóa nó khỏi danh sách
			Profiles[player] = nil -- Xóa profile khỏi danh sách
			print("Profile released for player:", player.Name)
		end
	end)

	profile:AddUserId(userId) -- Thêm UserId vào profile
	profile:Reconcile() -- Đồng bộ hóa profile với dữ liệu hiện tại

	Profiles[player] = profile -- Lưu profile vào danh sách Profiles
	Local.CreateLeaderstats(player) -- Tạo Leaderstats cho người chơi
	Shared.ProfileLoaded:Fire(player, profile.Data) -- Kích hoạt sự kiện ProfileLoaded với player và dữ liệu profile
end

-- Xóa profile của người chơi
function Local.RemoveProfile(player: Player)
	local profile = Profiles[player] -- Lấy profile của người chơi
	if profile then
		profile:Release() -- Giải phóng profile
		print("Profile removed for player:", player.Name)
	end
	
end



return Shared