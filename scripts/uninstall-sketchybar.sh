#!/usr/bin/env bash
# Undo the SketchyBar setup made on 2026-10-15.
#
#   uninstall-sketchybar.sh            ask before doing anything
#   uninstall-sketchybar.sh --dry-run  only print what would happen
#   uninstall-sketchybar.sh --yes      no confirmation prompt
#
# What it reverts, in order:
#   1. stops SketchyBar (login service) and its background helpers
#   2. restores ~/.config/aerospace/aerospace.toml from the pre-SketchyBar backup
#      (the current file is kept as aerospace.toml.with-sketchybar)
#   3. restores the menu-bar auto-hide prefs to what they were before
#   4. removes ~/.config/sketchybar (+ sketchybar-themes), ~/.config/matugen, ~/.config/borders,
#      ~/.cache/sketchybar
#   5. uninstalls brew packages added: sketchybar, borders, media-control, btop,
#      switchaudio-osx, blueutil — then untrusts + untaps FelixKratz/formulae
#   6. uninstalls matugen (cargo)
#
# Left alone on purpose (they existed before): AeroSpace, jq, cargo, your fonts.
# Note: ~/Library/Fonts/sketchybar-app-font.ttf was already there before and was
# only upgraded to v3.0.7 — it is kept.

set -u
export PATH="/opt/homebrew/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
export HOMEBREW_NO_AUTO_UPDATE=1

DRY=0; YES=0
for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;;
    --yes|-y)  YES=1 ;;
    -h|--help) sed -n '2,22p' "$0"; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 2 ;;
  esac
done

bold=$'\e[1m'; dim=$'\e[2m'; green=$'\e[32m'; yellow=$'\e[33m'; reset=$'\e[0m'
step() { printf '\n%s==> %s%s\n' "$bold" "$1" "$reset"; }
run()  { printf '%s  $ %s%s\n' "$dim" "$*" "$reset"; [ "$DRY" -eq 1 ] || "$@"; }
note() { printf '%s  ! %s%s\n' "$yellow" "$1" "$reset"; }

if [ "$DRY" -eq 0 ] && [ "$YES" -eq 0 ]; then
  printf 'This removes SketchyBar and everything installed with it. Continue? [y/N] '
  read -r ans; [[ "$ans" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }
fi

# ── 1. Stop everything ───────────────────────────────────────────
step "Stopping SketchyBar and helpers"
if brew services list 2>/dev/null | grep -q '^sketchybar '; then
  run brew services stop felixkratz/formulae/sketchybar
fi
if brew services list 2>/dev/null | grep -q '^borders '; then
  run brew services stop felixkratz/formulae/borders
fi
pgrep -x sketchybar >/dev/null && run pkill -x sketchybar
pgrep -x borders >/dev/null && run pkill -x borders
pgrep -f "sketchybar/plugins/media_stream.sh" >/dev/null && run pkill -f "sketchybar/plugins/media_stream.sh"
pgrep -f "media-control stream" >/dev/null && run pkill -f "media-control stream"
if [ -f "$HOME/.cache/sketchybar/caffeinate.pid" ]; then
  run kill "$(cat "$HOME/.cache/sketchybar/caffeinate.pid")" 2>/dev/null
fi

# ── 2. AeroSpace config ──────────────────────────────────────────
step "Restoring AeroSpace config"
AERO="$HOME/.config/aerospace"
if [ -f "$AERO/aerospace.toml.pre-sketchybar" ]; then
  run cp "$AERO/aerospace.toml" "$AERO/aerospace.toml.with-sketchybar"
  run mv "$AERO/aerospace.toml.pre-sketchybar" "$AERO/aerospace.toml"
  command -v aerospace >/dev/null && run aerospace reload-config
else
  note "No aerospace.toml.pre-sketchybar backup found — left aerospace.toml untouched."
  note "Remove by hand: exec-on-workspace-change, the sketchybar 'exec-and-forget' entries,"
  note "ctrl-alt-b/c/w bindings, and set gaps outer.top back to 10."
fi

# ── 3. Menu bar ──────────────────────────────────────────────────
step "Restoring menu bar auto-hide (was: 'In Full Screen Only')"
run defaults write NSGlobalDomain _HIHideMenuBar -bool false
run defaults write com.apple.controlcenter AutoHideMenuBarOption -int 2
note "macOS may not apply this live. Check System Settings → Menu Bar →"
note "'Automatically hide and show the menu bar' and pick 'In Full Screen Only'."

# ── 4. Config & cache files ──────────────────────────────────────
step "Removing config and cache files"
for p in "$HOME/.config/sketchybar" "$HOME/.config/sketchybar-themes" "$HOME/.config/matugen" "$HOME/.config/borders" "$HOME/.cache/sketchybar"; do
  [ -e "$p" ] && run rm -rf "$p"
done
for p in /tmp/sbaf.ttf /tmp/mt /tmp/matugen-install.log /tmp/sb_top.png /tmp/sb_left.png /tmp/sb_right.png /tmp/sb_1.png /tmp/sb_2.png /tmp/sb_3.png /tmp/sb_4.png; do
  [ -e "$p" ] && run rm -rf "$p"
done

# ── 5. Homebrew ──────────────────────────────────────────────────
step "Uninstalling Homebrew packages"
for f in sketchybar borders media-control btop switchaudio-osx blueutil; do
  brew list --formula "$f" >/dev/null 2>&1 && run brew uninstall --formula "$f"
done
run brew untrust --formula felixkratz/formulae/sketchybar 2>/dev/null
run brew untrust --formula felixkratz/formulae/borders 2>/dev/null
if brew tap 2>/dev/null | grep -qi '^felixkratz/formulae$'; then
  run brew untap felixkratz/formulae
fi

# ── 6. matugen ───────────────────────────────────────────────────
step "Uninstalling matugen"
if command -v cargo >/dev/null && cargo install --list 2>/dev/null | grep -q '^matugen '; then
  run cargo uninstall matugen
fi

printf '\n%sDone.%s ' "$green" "$reset"
[ "$DRY" -eq 1 ] && echo "(dry run — nothing was changed)" || echo "SketchyBar setup removed."
echo "You can delete this script too: rm \"$0\""
