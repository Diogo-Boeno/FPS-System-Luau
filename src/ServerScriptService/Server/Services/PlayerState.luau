-- Estado autoritativo de cada jogador no servidor: arma equipada e munição.
-- Usado pelo AntiCheat (cadência/munição) e atualizado pelo WeaponStateService.

local Players = game:GetService("Players")

local Weapons = require(game:GetService("ReplicatedStorage").Shared.Weapons.Weapons)

export type State = {
	id: string,
	config: Weapons.WeaponConfig,
	mag: number,
	reserve: number,
	lastFireTime: number,
	reloading: boolean,
}

local PlayerState = {}

local states: { [Player]: State } = {}

function PlayerState:init() end

function PlayerState:start()
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)
end

function PlayerState:Get(player: Player): State?
	return states[player]
end

function PlayerState:SetWeapon(player: Player, id: string, config: Weapons.WeaponConfig)
	states[player] = {
		id = id,
		config = config,
		mag = config.MagSize,
		reserve = config.ReserveAmmo,
		lastFireTime = 0,
		reloading = false,
	}
end

return PlayerState
