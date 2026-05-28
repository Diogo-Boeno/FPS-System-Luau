-- Valida se um tiro reportado pelo cliente é plausível antes de aplicar dano.
-- Checa: origem perto do personagem, distância dentro do alcance, alvo com
-- Humanoid, e hitPos coerente com a peça atingida. Retorna o Humanoid + headshot.

local Weapons = require(game:GetService("ReplicatedStorage").Shared.Weapons.Weapons)

-- Origem do tiro precisa estar perto da cabeça do jogador (impede origem forjada).
local MAX_ORIGIN_DIST = 12
-- Folga na distância máxima do alcance.
local RANGE_TOLERANCE = 1.1

local HitValidator = {}

function HitValidator:init() end
function HitValidator:start() end

local function findHumanoid(part: Instance): Humanoid?
	local current: Instance? = part
	while current do
		local humanoid = current:FindFirstChildOfClass("Humanoid")
		if humanoid then
			return humanoid
		end
		current = current.Parent
	end
	return nil
end

-- Retorna (humanoid, isHeadshot) se válido, ou nil se inválido / tiro no vazio.
function HitValidator:Validate(player: Player, data: any, config: Weapons.WeaponConfig): (Humanoid?, boolean)
	local char = player.Character
	if not char then return nil, false end

	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then return nil, false end

	if typeof(data.origin) ~= "Vector3" then return nil, false end
	if (data.origin - hrp.Position).Magnitude > MAX_ORIGIN_DIST then
		return nil, false
	end

	local hit = data.hit
	if typeof(hit) ~= "Instance" or not hit:IsA("BasePart") then
		return nil, false -- tiro no vazio: válido, mas sem dano
	end
	if typeof(data.hitPos) ~= "Vector3" then return nil, false end

	if (data.hitPos - data.origin).Magnitude > config.Range * RANGE_TOLERANCE then
		return nil, false
	end

	-- hitPos precisa estar coerente com a peça reportada (impede hitPos forjada).
	if (data.hitPos - hit.Position).Magnitude > hit.Size.Magnitude then
		return nil, false
	end

	local humanoid = findHumanoid(hit)
	if not humanoid or humanoid.Health <= 0 then
		return nil, false
	end

	-- Não pode acertar a si mesmo.
	if humanoid.Parent == char then
		return nil, false
	end

	local isHead = hit.Name == "Head"
	return humanoid, isHead
end

return HitValidator
