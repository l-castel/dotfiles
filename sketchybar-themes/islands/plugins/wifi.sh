#!/opt/homebrew/bin/bash
source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/icons.sh"
source "$CONFIG_DIR/settings.sh"

WIFI_DEV="$(networksetup -listallhardwareports | awk '/Wi-Fi/{getline; print $2}')"
WIFI_DEV="${WIFI_DEV:-en0}"

tailscale_ip() { tailscale ip -4 2>/dev/null | head -n1; }

case "$SENDER" in
  mouse.entered|mouse.exited|mouse.exited.global)
    "$CONFIG_DIR/plugins/popup_member.sh"; exit 0 ;;
  mouse.clicked)
    sketchybar --remove '/wifi\.row\..*/' >/dev/null 2>&1
    ip="$(ipconfig getifaddr "$WIFI_DEV")"
    power="$(networksetup -getairportpower "$WIFI_DEV" | awk '{print $NF}')"
    ts="$(tailscale_ip)"
    popup_row wifi.row.ip     wifi "$ICON_WIFI" "IP ${ip:-not connected} (click to copy)" "printf '%s' '$ip' | pbcopy"
    if [ -n "$ts" ]; then
      popup_row wifi.row.ts   wifi "$ICON_VPN"  "Tailscale on: $ts (click: disconnect)" "tailscale down"
    else
      popup_row wifi.row.ts   wifi "$ICON_VPN"  "Tailscale off (click: connect)" "tailscale up"
    fi
    if [ "$power" = "On" ]; then
      popup_row wifi.row.pwr  wifi "$ICON_WIFI_OFF" "Turn Wi-Fi off" "networksetup -setairportpower $WIFI_DEV off"
    else
      popup_row wifi.row.pwr  wifi "$ICON_WIFI" "Turn Wi-Fi on" "networksetup -setairportpower $WIFI_DEV on"
    fi
    popup_row wifi.row.set    wifi "$ICON_SETTINGS" "Wi-Fi settings…" "open 'x-apple.systempreferences:com.apple.wifi-settings-extension'"
    popup_fit wifi
    sketchybar --set wifi.row.ip icon.color="$ON_SURFACE_VARIANT" \
               --set "$NAME" popup.drawing=toggle
    exit 0 ;;
esac

ip="$(ipconfig getifaddr "$WIFI_DEV")"
if [ -n "$ip" ]; then icon="$ICON_WIFI"; color="$ON_SURFACE"
else                  icon="$ICON_WIFI_OFF"; color="$ON_SURFACE_VARIANT"; fi
# tint the icon when Tailscale is up
[ -n "$(tailscale_ip)" ] && color="$PRIMARY"

sketchybar --set "$NAME" icon="$icon" icon.color="$color"
