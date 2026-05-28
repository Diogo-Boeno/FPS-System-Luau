-- Validação de cadência e munição no servidor.
-- Pura (só lê o state) — quem consome munição e registra o tempo é o WeaponStateService.

local PlayerState = require(script.Parent.PlayerState)

-- Folga pra absorver latência/jitter: o cliente pode disparar um pouco antes do
-- servidor "achar" que o cooldown acabou. 0.85 = aceita até 15% mais rápido.
local FIRE_RATE_TOLERANCE = 0.85

local AntiCheat = {}

function AntiCheat:init() end
function AntiCheat:start() end

function AntiCheat:CanFire(state: PlayerState.State?): boolean
	if not state then return false end
	if state.reloading then return false end
	if state.mag <= 0 then return false end

	local elapsed = os.clock() - state.lastFireTime
	if elapsed < state.config.FireRate * FIRE_RATE_TOLERANCE then
		return false
	end

	return true
end

return AntiCheat
