-- Ctrl+Option+Space cycles the keyboard backlight: off -> 33% -> 66% -> 100% -> off.
-- Ctrl+Option+Shift+Space does the same for Night Shift (see the bottom of this file).

local BACKLIGHT_TOTAL_STEPS = 16
-- Keyboard steps from "off" for each level: off, 33%, 66%, 100%. Lua tables start at 1.
local LEVEL_TO_STEPS = { 0, 5, 11, BACKLIGHT_TOTAL_STEPS }
-- Extra presses are harmless at the bottom and make "off" reliable even if some presses are dropped.
local STEPS_TO_GUARANTEE_OFF = BACKLIGHT_TOTAL_STEPS + 4
-- macOS drops system key events that arrive too fast, so presses are paced.
local SECONDS_BETWEEN_PRESSES = 0.05

-- macOS has no API to read the backlight level, so we track it here and assume "off" at load.
local currentLevel = 1
local isPressing = false

-- Passing true makes macOS list Hammerspoon under Accessibility and show the permission prompt.
hs.accessibilityState(true)

local function pressBacklightKey(systemKeyName)
  hs.eventtap.event.newSystemKeyEvent(systemKeyName, true):post()
  hs.eventtap.event.newSystemKeyEvent(systemKeyName, false):post()
end

local function pressBacklightKeyPaced(systemKeyName, repeatCount)
  isPressing = true
  local pressesLeft = repeatCount
  hs.timer.doUntil(
    function() return pressesLeft == 0 end,
    function()
      pressBacklightKey(systemKeyName)
      pressesLeft = pressesLeft - 1
      if pressesLeft == 0 then isPressing = false end
    end,
    SECONDS_BETWEEN_PRESSES
  )
end

local function cycleKeyboardBacklight()
  if isPressing then return end
  if currentLevel < #LEVEL_TO_STEPS then
    local stepsToAdd = LEVEL_TO_STEPS[currentLevel + 1] - LEVEL_TO_STEPS[currentLevel]
    pressBacklightKeyPaced("ILLUMINATION_UP", stepsToAdd)
    currentLevel = currentLevel + 1
  else
    pressBacklightKeyPaced("ILLUMINATION_DOWN", STEPS_TO_GUARANTEE_OFF)
    currentLevel = 1
  end
end

hs.hotkey.bind({ "ctrl", "alt" }, "space", cycleKeyboardBacklight)

-- Ctrl+Option+Shift+Space cycles Night Shift warmth: off -> 33% -> 66% -> 100% -> off.

-- Hammerspoon does not inherit the shell PATH, so the Homebrew path is explicit.
local NIGHTLIGHT_PATH = "/opt/homebrew/bin/nightlight"
-- Warmth for each level: off, 33%, 66%, 100%. Lua tables start at 1.
local NIGHT_SHIFT_LEVEL_TO_WARMTH = { 0, 33, 66, 100 }

-- Night Shift state is not tracked here either, so we assume "off" at load.
local currentNightShiftLevel = 1

local function runNightlight(...)
  hs.task.new(NIGHTLIGHT_PATH, nil, { ... }):start()
end

local function setNightShiftWarmth(warmthPercent)
  if warmthPercent == 0 then
    runNightlight("off")
  else
    runNightlight("temp", tostring(warmthPercent))
    runNightlight("on")
  end
end

local function cycleNightShift()
  currentNightShiftLevel = currentNightShiftLevel % #NIGHT_SHIFT_LEVEL_TO_WARMTH + 1
  setNightShiftWarmth(NIGHT_SHIFT_LEVEL_TO_WARMTH[currentNightShiftLevel])
end

hs.hotkey.bind({ "ctrl", "alt", "shift" }, "space", cycleNightShift)
