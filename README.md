# macbook-backlight-keyboard-shortcut

Cycle the MacBook keyboard backlight with one keyboard shortcut, using [Hammerspoon](https://www.hammerspoon.org/).

**Ctrl+Option+Space** goes through these levels:

off → 33% → 66% → 100% → off

## Why Ctrl+Option+Space and not fn+space?

macOS cannot see the `fn` key, and `fn+space` is already used by macOS (emoji picker or dictation). So this uses a different combination.

## Install

1. Install Hammerspoon:
   ```bash
   brew install --cask hammerspoon
   ```
2. Copy the script to the Hammerspoon folder:
   ```bash
   mkdir -p ~/.hammerspoon
   cp init.lua ~/.hammerspoon/init.lua
   ```
   If you already have `~/.hammerspoon/init.lua`, add the contents of this `init.lua` to yours.
3. Start Hammerspoon: `open -a Hammerspoon`.
4. Give Hammerspoon permission: **System Settings → Privacy & Security → Accessibility → Hammerspoon → on**.
5. In the Hammerspoon menu bar icon, choose **Reload Config**.
6. Optional: turn on **Launch Hammerspoon at login** so the shortcut works after a restart.

## How it works

- The script sends the real `ILLUMINATION_UP` and `ILLUMINATION_DOWN` system keys.
- The keyboard has 16 steps. The levels are step 5 (33%), step 11 (66%) and step 16 (100%).
- macOS drops key events that arrive too fast, so the script sends one key press every 0.05 seconds. It ignores a new shortcut press while a cycle is running.
- "Off" sends 20 presses down, not 16. Extra presses do nothing at the bottom, so "off" always reaches off.

## Known limit

macOS has no way to read the backlight level. The script remembers its own level and assumes the backlight is **off** when Hammerspoon starts. If the backlight is on at that moment, press the shortcut until it reaches off. After that, the levels are correct.

## Change the settings

Edit these values at the top of `init.lua`:

| Setting | What it does |
|---|---|
| `LEVEL_TO_STEPS` | Keyboard steps for each level (0 to 16) |
| `SECONDS_BETWEEN_PRESSES` | Pause between key presses. Make it longer if levels are wrong |
| `hs.hotkey.bind({ "ctrl", "alt" }, "space", ...)` | The key combination |

## Tested on

MacBook Pro 16" (M1 Pro, `MacBookPro18,1`).
