#!/opt/homebrew/bin/bash
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/settings.sh"

DEV="$(networksetup -listallhardwareports | awk '/Wi-Fi/{getline; print $2}')"; DEV="${DEV:-en0}"
ts_ip() { tailscale ip -4 2>/dev/null | head -n1; }

case "$SENDER" in
  mouse.entered|mouse.exited|mouse.exited.global)
    "$CONFIG_DIR/plugins/popup_member.sh" wifi; exit 0 ;;
  mouse.clicked)
    sketchybar --remove '/wifi\.row\..*/' >/dev/null 2>&1
    ip="$(ipconfig getifaddr "$DEV")"; ts="$(ts_ip)"
    power="$(networksetup -getairportpower "$DEV" | awk '{print $NF}')"
    popup_text wifi.row.ip wifi "IP: ${ip:-NONE}" "$TEXT_HI"
    if [ -n "$ts" ]; then
      popup_text wifi.row.ts  wifi "TAILSCALE: $ts" "$TEXT_HI"
      popup_row  wifi.row.tsx wifi "DISCONNECT TAILSCALE" "tailscale down"
    else
      popup_row  wifi.row.tsx wifi "CONNECT TAILSCALE" "tailscale up"
    fi
    popup_row wifi.row.copy wifi "COPY IP" "printf '%s' '$ip' | pbcopy"
    if [ "$power" = On ]; then popup_row wifi.row.pwr wifi "TURN WI-FI OFF" "networksetup -setairportpower $DEV off"
    else popup_row wifi.row.pwr wifi "TURN WI-FI ON" "networksetup -setairportpower $DEV on"; fi
    popup_row wifi.row.set wifi "WI-FI SETTINGS..." "open 'x-apple.systempreferences:com.apple.wifi-settings-extension'"
    popup_fit wifi
    sketchybar --set "$NAME" popup.drawing=toggle
    exit 0 ;;
esac

if [ -n "$(ipconfig getifaddr "$DEV")" ]; then s="YES"; color="$TEXT"; else s="NO"; color="$WARN"; fi
[ -n "$(ts_ip)" ] && s="$s+VPN"
sketchybar --set "$NAME" label="[ WIFI: $s ]" label.color="$color"
