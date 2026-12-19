#!/usr/bin/env bash
# Usage: shortcut-config.sh get <setting> | set <setting> <value>
# Settings: backlight_enabled, backlight_shortcut, night_shift_enabled, night_shift_shortcut.
# init.lua watches the config file, so a change applies at once with no Hammerspoon reload.
set -euo pipefail

config_file="${HOME}/.config/macbook-backlight-keyboard-shortcut/config"

default_value_of() {
    case "$1" in
        backlight_enabled|night_shift_enabled) echo "true" ;;
        backlight_shortcut) echo "ctrl+alt+space" ;;
        night_shift_shortcut) echo "ctrl+alt+shift+space" ;;
        *) echo "Unknown setting: $1" >&2; exit 1 ;;
    esac
}

value_of() {
    local setting="$1" saved_value=""
    if [[ -f "${config_file}" ]]; then
        saved_value=$(sed -n "s/^${setting}=//p" "${config_file}" | tail -1)
    fi
    echo "${saved_value:-$(default_value_of "${setting}")}"
}

save() {
    local setting="$1" value="$2"
    default_value_of "${setting}" >/dev/null
    mkdir -p "$(dirname "${config_file}")"
    touch "${config_file}"
    local other_settings
    other_settings=$(grep -v "^${setting}=" "${config_file}" || true)
    { [[ -n "${other_settings}" ]] && echo "${other_settings}"; echo "${setting}=${value}"; } > "${config_file}"
}

case "${1:-}" in
    get) value_of "${2:?setting}" ;;
    set) save "${2:?setting}" "${3:?value}" ;;
    *) echo "Usage: $0 get <setting> | set <setting> <value>" >&2; exit 1 ;;
esac
