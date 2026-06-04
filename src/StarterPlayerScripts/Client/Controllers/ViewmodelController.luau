local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RENDER_PRIORITY = Enum.RenderPriority.Camera.Value + 1

local CameraController -- injetado em init para evitar require circular no topo

local ViewmodelController = {}

function ViewmodelController:init()
	CameraController = require(script.Parent.CameraController)
	self._model = nil :: Model?
	self._template = nil :: Model?
end

function ViewmodelController:start()
	self._template = ReplicatedStorage:WaitForChild("Viewmodels"):WaitForChild("Viewmodel")
	self:_spawn()

	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		self:_spawn()
	end)

	RunService:BindToRenderStep("ViewmodelUpdate", RENDER_PRIORITY, function()
		self:_update()
	end)
end

function ViewmodelController:_spawn()
	if self._model then
		self._model:Destroy()
	end
	self._model = (self._template :: Model):Clone()
	self._model.Parent = workspace.CurrentCamera
end

function ViewmodelController:_update()
	if not self._model or not self._model.PrimaryPart then return end
	self._model:PivotTo(CameraController:GetCFrame())
end

function ViewmodelController:SetVisible(visible: boolean)
	if not self._model then return end
	-- LocalTransparencyModifier preserva a transparência original de cada parte;
	-- 1 esconde por completo, 0 devolve ao valor configurado no modelo.
	for _, descendant in self._model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.LocalTransparencyModifier = if visible then 0 else 1
		end
	end
end

function ViewmodelController:GetMuzzle(): Attachment?
	if not self._model then return nil end
	return self._model:FindFirstChild("Muzzle", true) :: Attachment?
end

function ViewmodelController:GetAnimator(): Animator?
	if not self._model then return nil end
	local animController = self._model:FindFirstChildOfClass("AnimationController")
	if not animController then return nil end
	return animController:FindFirstChildOfClass("Animator") :: Animator
end

return ViewmodelController
