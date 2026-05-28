local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage.Shared.Framework.Loader)

local Controllers = script.Parent.Controllers

local InputController     = require(Controllers.InputController)
local CameraController    = require(Controllers.CameraController)
local ViewmodelController = require(Controllers.ViewmodelController)
local AnimationController = require(Controllers.AnimationController)
local EffectsController   = require(Controllers.EffectsController)
local WeaponController    = require(Controllers.WeaponController)
local UIController        = require(Controllers.UIController)

-- Ordem de registro = ordem do init() (sequencial)
Loader.register(InputController)
Loader.register(CameraController)
Loader.register(ViewmodelController)
Loader.register(AnimationController)
Loader.register(EffectsController)
Loader.register(WeaponController)
Loader.register(UIController)

Loader.start()

-- Equipa arma padrão após o start — mover para inventário futuramente
WeaponController:Equip("AK47")
