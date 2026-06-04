-- VFX de tiro (lado do atirador): tracer, bala-projétil e marca de impacto.
-- A bala viaja do cano até o ponto de impacto, deixa uma marca na superfície e
-- então cai com física, sumindo após um tempo.

local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

-- Depois do ViewmodelUpdate (Camera+1), pra ler a ponta do cano já reposicionada.
local EFFECTS_PRIORITY = Enum.RenderPriority.Camera.Value + 2

local TRACER_COLOR = Color3.fromRGB(255, 220, 120)
local TRACER_WIDTH = 0.12
local TRACER_FADE = 0.06 -- segundos até o tracer sumir

local BULLET_SPEED = 350 -- studs/s do projétil viajando
local BULLET_SIZE = Vector3.new(0.1, 0.1, 0.45)
local BULLET_COLOR = Color3.fromRGB(200, 170, 90)
local BULLET_LIFETIME = 4 -- segundos no chão antes de sumir

local IMPACT_SIZE = Vector3.new(0.5, 0.5, 0.05)
local IMPACT_COLOR = Color3.fromRGB(25, 25, 25)
local IMPACT_LIFETIME = 8 -- segundos da marca na superfície
-- Para uma marca de bala "real", adicione um Decal/Texture com seu asset id em _impact.
local IMPACT_TEXTURE: string? = nil

local MUZZLE_FLASH_COUNT = 1 -- partículas emitidas no "bang" por tiro

local CameraController -- injetado em init
local ViewmodelController --

local EffectsController = {}

function EffectsController:init()
	CameraController = require(script.Parent.CameraController)
	ViewmodelController = require(script.Parent.ViewmodelController)
	-- Tiros disparados no Heartbeat, processados no RenderStep seguinte pra que a
	-- origem (muzzle) seja lida em sincronia com o frame em que o viewmodel é renderizado.
	self._pending = {}
end

function EffectsController:start()
	RunService:BindToRenderStep("EffectsRender", EFFECTS_PRIORITY, function()
		if #self._pending == 0 then return end

		-- Lido aqui (após o ViewmodelUpdate), então bate com o cano renderizado.
		local muzzle = ViewmodelController:GetMuzzle()
		local from = if muzzle then muzzle.WorldPosition else CameraController:GetCFrame().Position
		for _, shot in self._pending do
			self:_muzzleFlash(muzzle)
			self:_tracer(from, shot.to)
			self:_bullet(from, shot.to, shot.normal)
		end
		table.clear(self._pending)
	end)
end

-- Clarão do cano: emite o ParticleEmitter "bang" que mora dentro do Muzzle.
function EffectsController:_muzzleFlash(muzzle: Attachment?)
	if not muzzle then return end
	local bang = muzzle:FindFirstChild("bang")
	if bang and bang:IsA("ParticleEmitter") then
		bang:Emit(MUZZLE_FLASH_COUNT)
	end
end

-- Chamado no Heartbeat. Só enfileira: o destino (hitPos) é um ponto fixo no mundo,
-- mas a origem (muzzle) só é lida no RenderStep pra evitar defasagem de 1 frame.
function EffectsController:Fire(hitPos: Vector3, normal: Vector3?)
	table.insert(self._pending, { to = hitPos, normal = normal })
end

function EffectsController:_tracer(from: Vector3, to: Vector3)
	local distance = (to - from).Magnitude
	if distance < 0.1 then return end

	local tracer = Instance.new("Part")
	tracer.Anchored = true
	tracer.CanCollide = false
	tracer.CanQuery = false
	tracer.CastShadow = false
	tracer.Material = Enum.Material.Neon
	tracer.Color = TRACER_COLOR
	tracer.Size = Vector3.new(TRACER_WIDTH, TRACER_WIDTH, distance)
	tracer.CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -distance / 2)
	tracer.Parent = Workspace

	TweenService:Create(tracer, TweenInfo.new(TRACER_FADE), { Transparency = 1 }):Play()
	Debris:AddItem(tracer, TRACER_FADE)
end

function EffectsController:_bullet(from: Vector3, to: Vector3, normal: Vector3?)
	local bullet = Instance.new("Part")
	bullet.Size = BULLET_SIZE
	bullet.Color = BULLET_COLOR
	bullet.Material = Enum.Material.Metal
	bullet.Anchored = true
	bullet.CanCollide = false
	bullet.CanQuery = false
	bullet.CFrame = CFrame.lookAt(from, to)
	bullet.Parent = Workspace

	local distance = (to - from).Magnitude
	local travelTime = math.max(distance / BULLET_SPEED, 0.02)
	local forward = if distance > 0.01 then (to - from).Unit else Vector3.zAxis

	local tween = TweenService:Create(
		bullet,
		TweenInfo.new(travelTime, Enum.EasingStyle.Linear),
		{ CFrame = CFrame.lookAt(to, to + forward) }
	)
	tween.Completed:Connect(function()
		self:_impact(to, normal)
		self:_drop(bullet, forward)
	end)
	tween:Play()
end

-- Solta a bala com física: cai, gira e some após BULLET_LIFETIME.
function EffectsController:_drop(bullet: BasePart, forward: Vector3)
	bullet.Anchored = false
	bullet.CanCollide = true
	bullet.AssemblyLinearVelocity = forward * 6 + Vector3.new(0, 5, 0)
	bullet.AssemblyAngularVelocity = Vector3.new(
		math.random(-12, 12),
		math.random(-12, 12),
		math.random(-12, 12)
	)
	Debris:AddItem(bullet, BULLET_LIFETIME)
end

-- Marca de impacto colada na superfície, orientada pela normal da colisão.
function EffectsController:_impact(pos: Vector3, normal: Vector3?)
	local n = normal or Vector3.yAxis

	local mark = Instance.new("Part")
	mark.Anchored = true
	mark.CanCollide = false
	mark.CanQuery = false
	mark.CastShadow = false
	mark.Material = Enum.Material.SmoothPlastic
	mark.Color = IMPACT_COLOR
	mark.Size = IMPACT_SIZE
	-- afasta 0.01 da superfície pra evitar z-fighting
	mark.CFrame = CFrame.lookAt(pos + n * 0.01, pos + n)
	mark.Parent = Workspace

	if IMPACT_TEXTURE then
		local decal = Instance.new("Decal")
		decal.Texture = IMPACT_TEXTURE
		decal.Face = Enum.NormalId.Front
		decal.Parent = mark
	end

	Debris:AddItem(mark, IMPACT_LIFETIME)
end

return EffectsController
