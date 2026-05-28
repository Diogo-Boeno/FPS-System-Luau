local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Loader = require(ReplicatedStorage.Shared.Framework.Loader)

-- Cria os Remotes antes de qualquer serviço/cliente tentar acessá-los.
-- O cliente usa WaitForChild, então a corrida de inicialização é segura.
local REMOTES = { "WeaponShoot", "WeaponEquip", "WeaponReload", "Hitmarker" }

local remotesFolder = Instance.new("Folder")
remotesFolder.Name = "Remotes"
for _, name in REMOTES do
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = remotesFolder
end
remotesFolder.Parent = ReplicatedStorage

local Services = ServerScriptService.Server.Services

local PlayerState = require(Services.PlayerState)
local AntiCheat = require(Services.AntiCheat)
local HitValidator = require(Services.HitValidator)
local DamageService = require(Services.DamageService)
local WeaponStateService = require(Services.WeaponStateService)

-- Ordem de registro = ordem do init() (sequencial).
Loader.register(PlayerState)
Loader.register(AntiCheat)
Loader.register(HitValidator)
Loader.register(DamageService)
Loader.register(WeaponStateService)

Loader.start()
