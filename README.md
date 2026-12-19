# macbook-backlight-keyboard-shortcut

Cycle the MacBook keyboard backlight and Night Shift with keyboard shortcuts, using [Hammerspoon](https://www.hammerspoon.org/).

| Shortcut | What it changes |
|---|---|
| **Ctrl+Option+Space** | Keyboard backlight |
| **Ctrl+Option+Shift+Space** | Night Shift warmth |

Each shortcut goes through these levels:

off → 33% → 66% → 100% → off

## SwiftBar menu

The ⌨️ menu bar item turns each shortcut on or off and lets you pick another shortcut from a list. The choice is saved in `~/.config/macbook-backlight-keyboard-shortcut/config` and applies at once. `install.sh` links `macbook-backlight.1h.sh` into your SwiftBar plugin folder.

## Why Ctrl+Option+Space and not fn+space?

macOS cannot see the `fn` key, and `fn+space` is already used by macOS (emoji picker or dictation). So this uses a different combination.

## Install

Run the script. It is safe to run again:

```bash
./install.sh
```

It does these things:

1. Installs Hammerspoon and `nightlight` with Homebrew (skips what is already installed).
2. Links `~/.hammerspoon/init.lua` to the `init.lua` in this repo. It moves an existing file to `init.lua.backup.<time>` first.
3. Restarts Hammerspoon so the new config is active.

The one step a script cannot do: **System Settings → Privacy & Security → Accessibility → Hammerspoon → on**.

Optional: turn on **Launch Hammerspoon at login** in the Hammerspoon menu so the shortcuts work after a restart.

`nightlight` builds from source, so macOS needs up-to-date Command Line Tools. If Homebrew says they are too old, update them in System Settings → Software Update.

## How it works

- The script sends the real `ILLUMINATION_UP` and `ILLUMINATION_DOWN` system keys.
- The keyboard has 16 steps. The levels are step 5 (33%), step 11 (66%) and step 16 (100%).
- macOS drops key events that arrive too fast, so the script sends one key press every 0.05 seconds. It ignores a new shortcut press while a cycle is running.
- "Off" sends 20 presses down, not 16. Extra presses do nothing at the bottom, so "off" always reaches off.

- The Night Shift shortcut runs `nightlight temp <33|66|100>` and `nightlight on`. "Off" runs `nightlight off`. The percentage is the Night Shift warmth slider (more % = warmer).

## Known limit

macOS has no way to read the backlight level. The script remembers its own level and assumes the backlight is **off** when Hammerspoon starts. If the backlight is on at that moment, press the shortcut until it reaches off. After that, the levels are correct.

The Night Shift shortcut has the same limit. It assumes Night Shift is **off** when Hammerspoon starts. If you change Night Shift in System Settings, the script does not know. Press the shortcut until it reaches off to sync again.

## Change the settings

Edit these values at the top of `init.lua`:

| Setting | What it does |
|---|---|
| `LEVEL_TO_STEPS` | Keyboard steps for each level (0 to 16) |
| `SECONDS_BETWEEN_PRESSES` | Pause between key presses. Make it longer if levels are wrong |
| `NIGHT_SHIFT_LEVEL_TO_WARMTH` | Night Shift warmth for each level (0 to 100) |
| `NIGHTLIGHT_PATH` | Where `nightlight` is installed (`brew --prefix` + `/bin/nightlight`) |
| `hs.hotkey.bind(...)` | The key combinations (one per shortcut) |

## Tested on

MacBook Pro 16" (M1 Pro, `MacBookPro18,1`).
