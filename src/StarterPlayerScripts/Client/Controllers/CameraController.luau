local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local SENSITIVITY = 0.3
local PITCH_LIMIT = 80
local EYE_HEIGHT = 1.5

-- Recoil: quão rápido a câmera segue o "soco" do tiro e quão rápido volta.
local RECOIL_SNAP = 18
local RECOIL_RECOVER = 9

local CameraController = {}

function CameraController:init()
	self.Camera = workspace.CurrentCamera
	self.Yaw = 0
	self.Pitch = 0

	-- recoil offset (X = pitch, Y = yaw). _target recebe o kick e decai;
	-- _current persegue o _target, dando o "soco" e a recuperação suave.
	self._recoilTarget = Vector3.zero
	self._recoilCurrent = Vector3.zero
end

local function hideDescendant(obj: Instance)
	if obj:IsA("BasePart") then
		(obj :: BasePart).Transparency = 1
	elseif obj:IsA("Decal") then
		(obj :: Decal).Transparency = 1
	end
end

local function hideCharacter(character: Model)
	for _, obj in character:GetDescendants() do
		hideDescendant(obj)
	end
end

function CameraController:start()
	self.Camera.CameraType = Enum.CameraType.Scriptable
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter

	local char = player.Character or player.CharacterAdded:Wait()
	char:WaitForChild("HumanoidRootPart")
	hideCharacter(char)
	char.DescendantAdded:Connect(hideDescendant)

	player.CharacterAdded:Connect(function(newChar)
		newChar:WaitForChild("HumanoidRootPart")
		hideCharacter(newChar)
		newChar.DescendantAdded:Connect(hideDescendant)
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			self.Yaw -= input.Delta.X * SENSITIVITY
			self.Pitch = math.clamp(self.Pitch - input.Delta.Y * SENSITIVITY, -PITCH_LIMIT, PITCH_LIMIT)
		end
	end)

	RunService:BindToRenderStep("CameraUpdate", Enum.RenderPriority.Camera.Value, function(dt)
		self:_update(dt)
	end)
end

-- Soma um kick de recoil. vertical = graus pra cima, horizontal = variação lateral.
function CameraController:AddRecoil(vertical: number, horizontal: number?)
	local h = horizontal or 0
	local side = (math.random() * 2 - 1) * h
	self._recoilTarget += Vector3.new(vertical, side, 0)
end

function CameraController:_update(dt: number)
	local char = player.Character
	if not char then return end

	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart
	if not hrp then return end

	-- _target decai pra zero (recuperação); _current persegue o _target (soco).
	self._recoilTarget = self._recoilTarget:Lerp(Vector3.zero, math.clamp(dt * RECOIL_RECOVER, 0, 1))
	self._recoilCurrent = self._recoilCurrent:Lerp(self._recoilTarget, math.clamp(dt * RECOIL_SNAP, 0, 1))

	local eyePos  = hrp.Position + Vector3.new(0, EYE_HEIGHT, 0)
	local rotation = CFrame.Angles(0, math.rad(self.Yaw + self._recoilCurrent.Y), 0)
		* CFrame.Angles(math.rad(self.Pitch + self._recoilCurrent.X), 0, 0)

	self.Camera.CFrame = CFrame.new(eyePos) * rotation
	hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, math.rad(self.Yaw), 0)
end

function CameraController:GetCFrame(): CFrame
	return self.Camera.CFrame
end

return CameraController
