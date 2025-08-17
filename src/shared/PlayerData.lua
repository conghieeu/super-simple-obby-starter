export type PlayerData = {
    stage: number,
    deaths: number,
    -- rebirhts: number,
    -- codes: { [string]: boolean },
    -- settings: { [string]: boolean },
    -- gamepasses: { [string]: boolean },
    -- vip: boolean,
}

local DEFAULT_PLAYER_DATA: PlayerData = {
    stage = 1,
    deaths = 0,
    -- rebirths = 0,
    -- codes = {},
    -- settings = {},
    -- gamepasses = {},
    -- vip = false,
}

local Shared = {}

Shared.PLAYER_DATA = DEFAULT_PLAYER_DATA

return Shared