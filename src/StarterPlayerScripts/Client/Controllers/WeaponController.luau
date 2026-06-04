local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local State = require(ReplicatedStorage.Shared.Framework.State)
local Net = require(ReplicatedStorage.Shared.Net.Net)
local Weapons = require(ReplicatedStorage.Shared.Weapons.Weapons)

local InputController     -- injetado em init
local AnimationController --
local CameraController    --
local EffectsController   --
local ViewmodelController --

local player = Players.LocalPlayer

local STATES = {
	IDLE = "IDLE",
	FIRING = "FIRING",
	RELOADING = "RELOADING",
	ADS = "ADS",
}

local WeaponController = {}

function WeaponController:init()
	InputController = require(script.Parent.InputController)
	AnimationController = require(script.Parent.AnimationController)
	CameraController = require(script.Parent.CameraController)
	EffectsController = require(script.Parent.EffectsController)
	ViewmodelController = require(script.Parent.ViewmodelController)

	self._config = nil
	self._weaponId = nil
	self._lastFireTime = 0

	-- Estado compartilhado via State (UIController pode ouvir)
	State.set("weapon.state", STATES.IDLE)
	State.set("weapon.mag", 0)
	State.set("weapon.reserve", 0)
end

function WeaponController:start()
	InputController.FirePressed:connect(function()
		if not self._config then return end
		if self._config.Automatic then
			self:_setFiring(true)
		else
			self:_tryFire()
		end
	end)

	InputController.FireReleased:connect(function()
		if State.get("weapon.state") == STATES.FIRING then
			self:_setState(STATES.IDLE)
		end
	end)

	InputController.AimPressed:connect(function()
		if State.get("weapon.state") == STATES.IDLE then
			self:_setState(STATES.ADS)
		end
	end)

	InputController.AimReleased:connect(function()
		if State.get("weapon.state") == STATES.ADS then
			self:_setState(STATES.IDLE)
		end
	end)

	InputController.ReloadPressed:connect(function()
		self:_tryReload()
	end)

	RunService.Heartbeat:Connect(function()
		if State.get("weapon.state") == STATES.FIRING then
			self:_tryFire()
		end
	end)
end

function WeaponController:Equip(weaponId: string)
	local config = Weapons[weaponId]
	if not config then
		warn(`[WeaponController] arma desconhecida: {weaponId}`)
		return
	end

	self._config = config
	self._weaponId = weaponId
	self._lastFireTime = 0
	self:_setState(STATES.IDLE)
	State.set("weapon.mag", config.MagSize)
	State.set("weapon.reserve", config.ReserveAmmo)

	-- Carrega as animações desta arma e entra em idle.
	for name, id in config.Animations do
		AnimationController:Load(name, id)
	end
	AnimationController:Play("Idle")

	ViewmodelController:SetVisible(true)

	-- Servidor passa a rastrear munição/cadência desta arma.
	Net:FireServer("WeaponEquip", weaponId)
end

-- Guarda a arma na hora: esconde o viewmodel, zera a config e avisa o servidor.
function WeaponController:Unequip()
	if not self._config then return end

	AnimationController:Stop("Idle")
	ViewmodelController:SetVisible(false)
	self._config = nil
	self._weaponId = nil
	self:_setState(STATES.IDLE)

	Net:FireServer("WeaponUnequip")
end

function WeaponController:_setState(state: string)
	State.set("weapon.state", state)
end

function WeaponController:_setFiring(on: boolean)
	local current = State.get("weapon.state")
	if on and (current == STATES.IDLE or current == STATES.ADS) then
		self:_setState(STATES.FIRING)
	elseif not on and current == STATES.FIRING then
		self:_setState(STATES.IDLE)
	end
end

function WeaponController:_canFire(): boolean
	if not self._config then return false end
	local state = State.get("weapon.state")
	if state == STATES.RELOADING then return false end
	if State.get("weapon.mag") <= 0 then return false end
	if tick() - self._lastFireTime < self._config.FireRate then return false end
	return true
end

function WeaponController:_tryFire()
	if not self:_canFire() then
		if State.get("weapon.mag") <= 0 then self:_tryReload() end
		return
	end

	self._lastFireTime = tick()
	State.set("weapon.mag", State.get("weapon.mag") - 1)

	local camCF = CameraController:GetCFrame()
	local origin = camCF.Position
	local direction = camCF.LookVector * self._config.Range

	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { player.Character }
	params.FilterType = Enum.RaycastFilterType.Exclude

	local result = workspace:Raycast(origin, direction, params)

	Net:FireServer("WeaponShoot", {
		weapon = self._weaponId,
		origin = origin,
		direction = direction,
		hit = result and result.Instance or nil,
		hitPos = result and result.Position or nil,
	})

	-- VFX locais: tracer/bala até onde acertou (ou até o alcance máximo no vazio).
	local hitPos = result and result.Position or (origin + direction)
	local normal = result and result.Normal or nil
	EffectsController:Fire(hitPos, normal)
	CameraController:AddRecoil(self._config.Recoil.Vertical, self._config.Recoil.Horizontal)

	AnimationController:Play("Fire", nil, true)
end

function WeaponController:_tryReload()
	if not self._config then return end
	local state = State.get("weapon.state")
	local mag = State.get("weapon.mag")
	local reserve = State.get("weapon.reserve")
	if state == STATES.RELOADING then return end
	if reserve <= 0 then return end
	if mag == self._config.MagSize then return end

	self:_setState(STATES.RELOADING)
	AnimationController:Play("Reload")
	Net:FireServer("WeaponReload")

	task.delay(self._config.ReloadTime, function()
		if State.get("weapon.state") ~= STATES.RELOADING then return end
		local needed = self._config.MagSize - State.get("weapon.mag")
		local given  = math.min(needed, State.get("weapon.reserve"))
		State.set("weapon.mag", State.get("weapon.mag") + given)
		State.set("weapon.reserve", State.get("weapon.reserve") - given)
		self:_setState(STATES.IDLE)
	end)
end

return WeaponController
