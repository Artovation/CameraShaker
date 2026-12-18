local CameraShakeInstance = {}
CameraShakeInstance.__index = CameraShakeInstance

local V3 = Vector3.new
local NOISE = math.noise

CameraShakeInstance.CameraShakeState = {
	FadingIn = 0;
	FadingOut = 1;
	Sustained = 2;
	Inactive = 3;
}

type State = {
	Magnitude: number, Roughness: number, PositionInfluence: Vector3, RotationInfluence: Vector3,
	DeleteOnInactive: boolean, roughMod: number, magnMod: number, fadeOutDuration: number,
	fadeInDuration: number, sustain: boolean, currentFadeTime: number, tick: number, _camShakeInstance: boolean,
}
export type Shake = typeof(setmetatable({} :: State, CameraShakeInstance))

function CameraShakeInstance.new(magnitude: number, roughness: number, fadeInTime: number?, fadeOutTime: number?): Shake

	if fadeInTime == nil then fadeInTime = 0 end
	if fadeOutTime == nil then fadeOutTime = 0 end

	assert(type(magnitude) == "number", "Magnitude must be a number")
	assert(type(roughness) == "number", "Roughness must be a number")
	assert(type(fadeInTime) == "number", "FadeInTime must be a number")
	assert(type(fadeOutTime) == "number", "FadeOutTime must be a number")

	local self = setmetatable({
		Magnitude = magnitude;
		Roughness = roughness;
		PositionInfluence = V3();
		RotationInfluence = V3();
		DeleteOnInactive = true;
		roughMod = 1;
		magnMod = 1;
		fadeOutDuration = fadeOutTime;
		fadeInDuration = fadeInTime;
		sustain = (fadeInTime > 0);
		currentFadeTime = (fadeInTime > 0 and 0 or 1);
		tick = Random.new():NextNumber(-100, 100);
		_camShakeInstance = true;
	}, CameraShakeInstance)

	return self
end

function CameraShakeInstance.UpdateShake(self: Shake, dt: number)

	local _tick = self.tick
	local currentFadeTime = self.currentFadeTime

	local offset = V3(
		NOISE(_tick, 0) * 0.5,
		NOISE(0, _tick) * 0.5,
		NOISE(_tick, _tick) * 0.5
	)

	if self.fadeInDuration > 0 and self.sustain then
		if currentFadeTime < 1 then
			currentFadeTime = math.min(1, currentFadeTime + dt / self.fadeInDuration)
		elseif self.fadeOutDuration > 0 then
			self.sustain = false
		end
	end

	if not self.sustain then
		currentFadeTime = if self.fadeOutDuration > 0 then math.max(0, currentFadeTime - dt / self.fadeOutDuration) else 0
	end

	if self.sustain then
		self.tick = _tick + (dt * self.Roughness * self.roughMod)
	else
		self.tick = _tick + (dt * self.Roughness * self.roughMod * currentFadeTime)
	end

	self.currentFadeTime = currentFadeTime

	return offset * self.Magnitude * self.magnMod * currentFadeTime
end

function CameraShakeInstance.StartFadeOut(self: Shake, fadeOutTime: number)
	if fadeOutTime == 0 then
		self.currentFadeTime = 0
	end
	self.fadeOutDuration = fadeOutTime
	self.fadeInDuration = 0
	self.sustain = false
end

function CameraShakeInstance.StartFadeIn(self: Shake, fadeInTime: number?)
	if (fadeInTime or self.fadeInDuration) == 0 then
		self.currentFadeTime = 1
	end
	self.fadeInDuration = fadeInTime or self.fadeInDuration
	self.fadeOutDuration = 0
	self.sustain = true
end

function CameraShakeInstance.GetScaleRoughness(self: Shake)
	return self.roughMod
end

function CameraShakeInstance.SetScaleRoughness(self: Shake, v: number)
	self.roughMod = v
end

function CameraShakeInstance.GetScaleMagnitude(self: Shake)
	return self.magnMod
end

function CameraShakeInstance.SetScaleMagnitude(self: Shake, v: number)
	self.magnMod = v
end

function CameraShakeInstance.GetNormalizedFadeTime(self: Shake)
	return self.currentFadeTime
end

function CameraShakeInstance.IsShaking(self: Shake)
	return (self.currentFadeTime > 0 or self.sustain)
end

function CameraShakeInstance.IsFadingOut(self: Shake)
	return ((not self.sustain) and self.currentFadeTime > 0)
end

function CameraShakeInstance.IsFadingIn(self: Shake)
	return (self.currentFadeTime < 1 and self.sustain and self.fadeInDuration > 0)
end

function CameraShakeInstance.GetState(self: Shake)
	if self:IsFadingIn() then
		return CameraShakeInstance.CameraShakeState.FadingIn
	elseif self:IsFadingOut() then
		return CameraShakeInstance.CameraShakeState.FadingOut
	elseif self:IsShaking() then
		return CameraShakeInstance.CameraShakeState.Sustained
	else
		return CameraShakeInstance.CameraShakeState.Inactive
	end
end

return CameraShakeInstance
