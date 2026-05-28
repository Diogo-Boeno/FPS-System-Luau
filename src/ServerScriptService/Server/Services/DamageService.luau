-- Aplica dano no Humanoid alvo e manda feedback de hitmarker pro atirador.

local Net = require(game:GetService("ReplicatedStorage").Shared.Net.Net)

local DamageService = {}

function DamageService:init() end
function DamageService:start() end

function DamageService:Apply(fromPlayer: Player, humanoid: Humanoid, amount: number)
	if humanoid.Health <= 0 then return end

	humanoid:TakeDamage(amount)

	Net:FireClient(fromPlayer, "Hitmarker", {
		amount = amount,
		killed = humanoid.Health <= 0,
	})
end

return DamageService
