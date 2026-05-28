local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Framework.Signal)

local InputController = {}

function InputController:init()
	self.FirePressed = Signal.new()
	self.FireReleased = Signal.new()
	self.AimPressed = Signal.new()
	self.AimReleased = Signal.new()
	self.ReloadPressed  = Signal.new()
	self.SprintPressed  = Signal.new()
	self.SprintReleased = Signal.new()

	self.IsFiring = false
	self.IsAiming = false
	self.IsSprinting = false
end

function InputController:start()
	ContextActionService:BindAction("Fire", function(_, state)
		if state == Enum.UserInputState.Begin then
			self.IsFiring = true
			self.FirePressed:fire()
		elseif state == Enum.UserInputState.End then
			self.IsFiring = false
			self.FireReleased:fire()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.UserInputType.MouseButton1)

	ContextActionService:BindAction("Aim", function(_, state)
		if state == Enum.UserInputState.Begin then
			self.IsAiming = true
			self.AimPressed:fire()
		elseif state == Enum.UserInputState.End then
			self.IsAiming = false
			self.AimReleased:fire()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.UserInputType.MouseButton2)

	ContextActionService:BindAction("Reload", function(_, state)
		if state == Enum.UserInputState.Begin then
			self.ReloadPressed:fire()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.R)

	ContextActionService:BindAction("Sprint", function(_, state)
		if state == Enum.UserInputState.Begin then
			self.IsSprinting = true
			self.SprintPressed:fire()
		elseif state == Enum.UserInputState.End then
			self.IsSprinting = false
			self.SprintReleased:fire()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.LeftShift)
end

return InputController
