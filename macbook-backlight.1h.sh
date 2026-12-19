#!/usr/bin/env bash
# SwiftBar plugin: turn the keyboard backlight and Night Shift shortcuts on or off, and change them.
# Changes refresh the menu themselves, so the 1h interval in the file name only matters as a fallback.
set -euo pipefail

script_dir="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
config_script="${script_dir}/shortcut-config.sh"

# Ctrl+Option+Space is kept first because it is the default for the backlight.
SHORTCUT_CHOICES=(
    "ctrl+alt+space" "ctrl+alt+shift+space" "ctrl+alt+b" "ctrl+alt+k"
    "ctrl+alt+n" "ctrl+alt+shift+b" "ctrl+alt+shift+n" "cmd+alt+space" "ctrl+shift+space"
)

readable_shortcut() {
    local shortcut="$1"
    shortcut="${shortcut//ctrl+/⌃}"
    shortcut="${shortcut//alt+/⌥}"
    shortcut="${shortcut//shift+/⇧}"
    shortcut="${shortcut//cmd+/⌘}"
    echo "${shortcut/space/Space}"
}

print_feature_menu() {
    local feature="$1" title="$2"
    local enabled shortcut
    enabled=$("${config_script}" get "${feature}_enabled")
    shortcut=$("${config_script}" get "${feature}_shortcut")

    if [[ "${enabled}" == "true" ]]; then
        echo "${title}: on ($(readable_shortcut "${shortcut}"))"
        echo "-- Turn off | bash=${config_script} param1=set param2=${feature}_enabled param3=false terminal=false refresh=true"
    else
        echo "${title}: off | color=gray"
        echo "-- Turn on | bash=${config_script} param1=set param2=${feature}_enabled param3=true terminal=false refresh=true"
    fi
    echo "-- Change shortcut"
    for choice in "${SHORTCUT_CHOICES[@]}"; do
        local mark=""
        [[ "${choice}" == "${shortcut}" ]] && mark="✓ "
        echo "---- ${mark}$(readable_shortcut "${choice}") | bash=${config_script} param1=set param2=${feature}_shortcut param3=${choice} terminal=false refresh=true"
    done
}

echo "⌨️"
echo "---"
print_feature_menu backlight "Keyboard backlight"
print_feature_menu night_shift "Night Shift"
