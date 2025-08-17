
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerData = require(ReplicatedStorage.Data.PlayerData) -- Mẫu dữ liệu người chơi

export type UpdateStateAction = 
    {
        type: "UpdateState",
        amount: number,
    } | 
    {
        type: "UpdateDeaths",
        amount: number,
    }

-- Kiểu dữ liệu cho hành động cập nhật trạng thái người chơi
-- local action: UpdateStateAction = {
--     type = "UpdateState",
--     amount = 1, -- Mặc định tăng stage lên 1
-- }

-- Hàm kiểm tra hành động cập nhật trạng thái người chơi
-- test(playerData, action)

-- Hàm để cập nhật trạng thái người chơi
return function (playerData: PlayerData.PlayerData, action: UpdateStateAction)
    -- Kiểm tra loại hành động và cập nhật trạng thái người chơi
    if action.type == "UpdateState" then 
        playerData.stage += action.amount
    elseif action.type == "UpdateDeaths" then
        playerData.deaths += action.amount
    else
        error("Invalid action type: " .. tostring(action.type))
    end
end