local ViewmodelController -- injetado em init

local AnimationController = {}

function AnimationController:init()
	ViewmodelController  = require(script.Parent.ViewmodelController)
	self._animator = nil :: Animator?
	self._tracks   = {} :: { [string]: AnimationTrack }
end

function AnimationController:start()
	local animator = ViewmodelController:GetAnimator()
	if not animator then
		warn("[AnimationController] Viewmodel não tem Animator — adicione um filho Animator dentro do AnimationController no Studio")
		return
	end
	self._animator = animator
end

function AnimationController:Load(name: string, id: string): AnimationTrack?
	if not self._animator then return nil end
	local anim = Instance.new("Animation")
	anim.AnimationId = id
	local track = self._animator:LoadAnimation(anim)
	self._tracks[name] = track
	return track
end

function AnimationController:Play(name: string, fadeTime: number?, restart: boolean?)
	local track = self._tracks[name]
	if not track then return end
	if restart and track.IsPlaying then
		track.TimePosition = 0 -- reinicia sem refazer o fade (ex: tiro automático)
	else
		track:Play(fadeTime or 0.1)
	end
end

function AnimationController:Stop(name: string, fadeTime: number?)
	local track = self._tracks[name]
	if track then track:Stop(fadeTime or 0.1) end
end

function AnimationController:Get(name: string): AnimationTrack?
	return self._tracks[name]
end

return AnimationController
