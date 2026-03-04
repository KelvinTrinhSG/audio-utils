--[[
	AudioUtils
	Composable sound-effect presets managed by a Trove for easy cleanup.

	Usage:
		local AudioUtils = require(path.to.audioutils)

		local fx = AudioUtils.new()

		-- Apply built-in presets to a Sound instance
		fx:ApplyPreset("Nightmare", sound)
		fx:ApplyPreset("Reverb", sound)

		-- Or apply a custom preset
		fx:Apply(sound, {
			{ Class = "PitchShiftSoundEffect", Props = { Octave = 0.8 } },
			{ Class = "EchoSoundEffect",       Props = { Delay = 0.2, Feedback = 0.4 } },
		})

		-- Remove all applied effects
		fx:Clean()

		-- Destroy the instance entirely
		fx:Destroy()
]]

local Trove = require(script.Parent.trove)

local AudioUtils = {}
AudioUtils.__index = AudioUtils

------------------------------------------------------------------------
-- Built-in presets
------------------------------------------------------------------------

local PRESETS = {
	Nightmare = {
		{ Class = "EchoSoundEffect",       Props = { Delay = 0.1, Feedback = 0.5 } },
		{ Class = "EqualizerSoundEffect",   Props = { HighGain = -10, MidGain = -5, LowGain = 5 } },
		{ Class = "PitchShiftSoundEffect",  Props = { Octave = 0.9 } },
	},

	Reverb = {
		{ Class = "ReverbSoundEffect", Props = { DecayTime = 2, Density = 1, Diffusion = 1 } },
	},

	Horror = {
		{ Class = "EchoSoundEffect",       Props = { Delay = 0.15, Feedback = 0.6 } },
		{ Class = "ReverbSoundEffect",     Props = { DecayTime = 3, Density = 0.8, Diffusion = 0.6 } },
		{ Class = "PitchShiftSoundEffect", Props = { Octave = 0.75 } },
		{ Class = "EqualizerSoundEffect",  Props = { HighGain = -15, MidGain = -8, LowGain = 8 } },
	},

	Underwater = {
		{ Class = "EqualizerSoundEffect",  Props = { HighGain = -20, MidGain = -10, LowGain = 0 } },
		{ Class = "ReverbSoundEffect",     Props = { DecayTime = 1.5, Density = 1, Diffusion = 1 } },
	},
}

------------------------------------------------------------------------
-- Constructor
------------------------------------------------------------------------

function AudioUtils.new()
	local self = setmetatable({}, AudioUtils)
	self._trove = Trove.new()
	return self
end

------------------------------------------------------------------------
-- Register a custom preset at runtime
------------------------------------------------------------------------

function AudioUtils.RegisterPreset(name, effectList)
	PRESETS[name] = effectList
end

------------------------------------------------------------------------
-- Apply a named preset
------------------------------------------------------------------------

function AudioUtils:ApplyPreset(presetName, sound)
	local preset = PRESETS[presetName]
	if not preset then
		warn("[AudioUtils] Unknown preset: " .. tostring(presetName))
		return
	end
	self:Apply(sound, preset)
end

------------------------------------------------------------------------
-- Apply a custom effect list  { { Class = "…", Props = {…} }, … }
------------------------------------------------------------------------

function AudioUtils:Apply(sound, effectList)
	for _, entry in ipairs(effectList) do
		local fx = self._trove:Add(Instance.new(entry.Class))
		if entry.Props then
			for prop, value in pairs(entry.Props) do
				fx[prop] = value
			end
		end
		fx.Parent = sound
	end
end

------------------------------------------------------------------------
-- Remove all applied effects (keeps the instance alive for reuse)
------------------------------------------------------------------------

function AudioUtils:Clean()
	self._trove:Clean()
end

------------------------------------------------------------------------
-- Destroy the instance
------------------------------------------------------------------------

function AudioUtils:Destroy()
	self._trove:Destroy()
end

return AudioUtils
