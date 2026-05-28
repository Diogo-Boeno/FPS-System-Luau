-- Orquestra o ciclo de tiro no servidor: recebe os eventos do cliente, valida
-- (AntiCheat -> HitValidator) e aplica dano (DamageService). Mantém a munição
-- autoritativa via PlayerState.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net.Net)
local Weapons = require(ReplicatedStorage.Shared.Weapons.Weapons)

local PlayerState, AntiCheat, HitValidator, DamageService

local WeaponStateService = {}

function WeaponStateService:init()
	PlayerState = require(script.Parent.PlayerState)
	AntiCheat = require(script.Parent.AntiCheat)
	HitValidator = require(script.Parent.HitValidator)
	DamageService = require(script.Parent.DamageService)
end

function WeaponStateService:start()
	Net:OnServerEvent("WeaponEquip", function(player, weaponId)
		local config = Weapons[weaponId]
		if not config then return end
		PlayerState:SetWeapon(player, weaponId, config)
	end)

	Net:OnServerEvent("WeaponReload", function(player)
		local state = PlayerState:Get(player)
		if not state then return end
		if state.reloading then return end
		if state.reserve <= 0 then return end
		if state.mag >= state.config.MagSize then return end

		state.reloading = true
		task.delay(state.config.ReloadTime, function()
			-- Jogador pode ter saído ou trocado de arma nesse meio tempo.
			if PlayerState:Get(player) ~= state then return end
			local needed = state.config.MagSize - state.mag
			local given = math.min(needed, state.reserve)
			state.mag += given
			state.reserve -= given
			state.reloading = false
		end)
	end)

	Net:OnServerEvent("WeaponShoot", function(player, data)
		if typeof(data) ~= "table" then return end

		local state = PlayerState:Get(player)
		if not state then return end

		-- A arma reportada precisa bater com a equipada.
		if data.weapon ~= state.id then return end

		if not AntiCheat:CanFire(state) then return end

		-- Consome munição e registra o tempo do tiro.
		state.mag -= 1
		state.lastFireTime = os.clock()

		local humanoid, isHead = HitValidator:Validate(player, data, state.config)
		if not humanoid then return end

		local damage = state.config.Damage
		if isHead then
			damage *= state.config.HeadMultiplier
		end

		DamageService:Apply(player, humanoid, damage)
	end)
end

return WeaponStateService
