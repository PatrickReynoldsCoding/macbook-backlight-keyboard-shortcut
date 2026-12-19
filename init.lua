-- Ctrl+Option+Space (the default; the SwiftBar menu can change it) cycles the keyboard backlight: off -> 33% -> 66% -> 100% -> off.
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


-- The SwiftBar menu (macbook-backlight.1h.sh) turns each shortcut on or off and changes it by editing
-- this file through shortcut-config.sh. We rebind on every change, so the levels tracked above survive.

local CONFIG_DIRECTORY = os.getenv("HOME") .. "/.config/macbook-backlight-keyboard-shortcut"
local CONFIG_FILE = CONFIG_DIRECTORY .. "/config"
local MODIFIER_NAMES = { ctrl = true, alt = true, shift = true, cmd = true }

-- Same defaults as shortcut-config.sh.
local DEFAULT_CONFIG = {
  backlight_enabled = "true",
  backlight_shortcut = "ctrl+alt+space",
  night_shift_enabled = "true",
  night_shift_shortcut = "ctrl+alt+shift+space",
}

local function readConfig()
  local config = {}
  for setting, value in pairs(DEFAULT_CONFIG) do config[setting] = value end
  local file = io.open(CONFIG_FILE, "r")
  if file then
    for line in file:lines() do
      local setting, value = line:match("^([%w_]+)=(.+)$")
      if setting and DEFAULT_CONFIG[setting] then config[setting] = value end
    end
    file:close()
  end
  return config
end

-- "ctrl+alt+space" -> { "ctrl", "alt" }, "space". Returns nil for a shortcut we cannot read.
local function splitShortcut(shortcut)
  local parts = {}
  for part in shortcut:gmatch("[^+]+") do table.insert(parts, part) end
  local keyName = table.remove(parts)
  for _, modifier in ipairs(parts) do
    if not MODIFIER_NAMES[modifier] then return nil end
  end
  if not keyName or #parts == 0 then return nil end
  return parts, keyName
end

local boundHotkeys = {}

local function bindFromConfig(config, featureName, action)
  if config[featureName .. "_enabled"] ~= "true" then return end
  local modifiers, keyName = splitShortcut(config[featureName .. "_shortcut"])
  if modifiers then
    table.insert(boundHotkeys, hs.hotkey.bind(modifiers, keyName, action))
  end
end

local function applyConfig()
  for _, hotkey in ipairs(boundHotkeys) do hotkey:delete() end
  boundHotkeys = {}
  local config = readConfig()
  bindFromConfig(config, "backlight", cycleKeyboardBacklight)
  bindFromConfig(config, "night_shift", cycleNightShift)
end

hs.fs.mkdir(CONFIG_DIRECTORY)
applyConfig()
-- Kept in a global so it is not garbage collected.
configWatcher = hs.pathwatcher.new(CONFIG_DIRECTORY, applyConfig):start()
