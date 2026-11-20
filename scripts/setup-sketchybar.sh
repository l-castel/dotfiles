#!/bin/bash
# ╭──────────────────────────────────────────────────────────────────╮
# │  Bootstrap: SketchyBar + JankyBorders + matugen colours          │
# │  on a fresh (Apple Silicon) Mac whose ~/.config already holds    │
# │  the dotfiles: sketchybar/ borders/ matugen/ aerospace/          │
# ╰──────────────────────────────────────────────────────────────────╯
#   setup-sketchybar.sh              interactive (asks before starting)
#   setup-sketchybar.sh --dry-run    print every step, change nothing
#   setup-sketchybar.sh --yes        no prompts
#   setup-sketchybar.sh --no-aerospace   don't install AeroSpace
#   setup-sketchybar.sh --theme islands  activate another theme (default: the
#                                        one ~/.config/sketchybar links to, else minimal)
#
# Safe to re-run: anything already installed / configured is skipped.
# Runs with macOS's stock bash 3.2 on purpose (Homebrew bash isn't there yet).

set -u
DRY=0; YES=0; AERO=1; THEME=""
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY=1 ;;
    --yes|-y) YES=1 ;;
    --no-aerospace) AERO=0 ;;
    --theme) shift; THEME="${1:-}"; [ -n "$THEME" ] || { echo "--theme needs a name" >&2; exit 2; } ;;
    --theme=*) THEME="${1#--theme=}" ;;
    -h|--help) sed -n '2,16p' "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

CFG="$HOME/.config"
SB="$CFG/sketchybar"
THEMES="$CFG/sketchybar-themes"
[ -n "$THEME" ] || THEME="$(basename "$(readlink "$SB" 2>/dev/null || echo minimal)")"
APP_FONT_VERSION="v3.0.7"     # must match helpers/icon_map.sh
BREW_FORMULAE="bash jq imagemagick media-control btop switchaudio-osx blueutil"
TAP_FORMULAE="felixkratz/formulae/sketchybar felixkratz/formulae/borders"

b=$'\e[1m'; d=$'\e[2m'; g=$'\e[32m'; y=$'\e[33m'; r=$'\e[31m'; x=$'\e[0m'
step() { printf '\n%s==> %s%s\n' "$b" "$1" "$x"; }
ok()   { printf '%s  ✓ %s%s\n' "$g" "$1" "$x"; }
note() { printf '%s  ! %s%s\n' "$y" "$1" "$x"; MANUAL="${MANUAL:-}"$'\n'"  • $1"; }
die()  { printf '%s  ✗ %s%s\n' "$r" "$1" "$x"; exit 1; }
run()  { printf '%s  $ %s%s\n' "$d" "$*" "$x"; [ "$DRY" -eq 1 ] || "$@"; }
have() { command -v "$1" >/dev/null 2>&1; }
MANUAL=""

# ── 0. Preflight ─────────────────────────────────────────────────────
step "Preflight"
[ "$(uname -s)" = Darwin ] || die "This is for macOS."
[ "$(uname -m)" = arm64 ] || note "Not Apple Silicon: the scripts' shebangs point at /opt/homebrew/bin/bash — adjust them for /usr/local."
# Themes live in ~/.config/sketchybar-themes/<name>; ~/.config/sketchybar is a link to the active one
[ -f "$THEMES/$THEME/sketchybarrc" ] || die "No theme '$THEME' in ${THEMES/#$HOME/~}."
if [ -e "$SB" ] && [ ! -L "$SB" ]; then
  die "~/.config/sketchybar is a real folder, not a theme link — move it into ${THEMES/#$HOME/~} first."
fi
if [ "$(readlink "$SB" 2>/dev/null)" = "sketchybar-themes/$THEME" ]; then ok "theme: $THEME"
else run ln -sfn "sketchybar-themes/$THEME" "$SB"; fi
missing=0
# matugen aborts if any template in its config is missing, so check those too
for f in "$SB/sketchybarrc" "$SB/settings.sh" "$SB/scripts/wallpaper.sh" "$SB/scripts/accent.sh" \
         "$CFG/borders/bordersrc" "$CFG/matugen/config.toml" \
         $(sed -nE "s/^input_path *= *'([^']+)'.*/\1/p" "$CFG/matugen/config.toml" 2>/dev/null | sed "s#^~#$HOME#"); do
  if [ -e "$f" ]; then ok "${f/#$HOME/~}"; else printf '%s  ✗ missing %s%s\n' "$r" "${f/#$HOME/~}" "$x"; missing=1; fi
done
[ "$missing" -eq 0 ] || die "Dotfiles incomplete — copy them into ~/.config first."
[ -f "$CFG/aerospace/aerospace.toml" ] || note "No ~/.config/aerospace/aerospace.toml — workspaces in the bar need AeroSpace + that config."

if [ "$DRY" -eq 0 ] && [ "$YES" -eq 0 ]; then
  printf '\nInstall and configure everything above? [y/N] '; read -r ans
  case "$ans" in y|Y) ;; *) echo "Aborted."; exit 1 ;; esac
fi

# ── 1. Homebrew ──────────────────────────────────────────────────────
step "Homebrew"
if ! have brew && [ ! -x /opt/homebrew/bin/brew ]; then
  note "Installing Homebrew (official installer, will ask for your password)."
  if [ "$DRY" -eq 1 ]; then
    printf '%s  $ /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"%s\n' "$d" "$x"
  else
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" || die "Homebrew install failed."
  fi
fi
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ENV_HINTS=1
have brew && ok "brew $(brew --version 2>/dev/null | head -1 | awk '{print $2}')"
export PATH="/opt/homebrew/bin:$HOME/.cargo/bin:$PATH"

brew_has_trust() { brew commands 2>/dev/null | grep -qx trust; }

# ── 2. Packages ──────────────────────────────────────────────────────
step "Taps & packages"
brew tap 2>/dev/null | grep -qx felixkratz/formulae || run brew tap felixkratz/formulae
if brew_has_trust; then
  for f in $TAP_FORMULAE; do run brew trust --formula "$f"; done
fi
for f in $BREW_FORMULAE $TAP_FORMULAE; do
  if brew list --formula "${f##*/}" >/dev/null 2>&1; then ok "${f##*/}"; else run brew install "$f"; fi
done

if [ "$AERO" -eq 1 ]; then
  if brew list --cask aerospace >/dev/null 2>&1 || [ -d /Applications/AeroSpace.app ]; then ok "AeroSpace"
  else
    brew_has_trust && run brew trust --cask nikitabobko/tap/aerospace
    run brew install --cask nikitabobko/tap/aerospace
  fi
fi

# ── 3. Fonts ─────────────────────────────────────────────────────────
step "Fonts"
font_present() { ls "$HOME/Library/Fonts" /Library/Fonts 2>/dev/null | grep -qi "$1"; }
# "<file name pattern>:<cask>" for every font a theme's settings.sh uses
case "$THEME" in
  minimal) FONTS="DepartureMono:font-departure-mono" ;;
  islands|tui) FONTS="JetBrainsMonoNerdFont:font-jetbrains-mono-nerd-font sketchybar-app-font:font-sketchybar-app-font" ;;
  *)       FONTS=""; note "No font list for theme '$THEME' — install its fonts by hand (see its settings.sh)." ;;
esac
for f in $FONTS; do
  if font_present "${f%%:*}"; then ok "${f#*:}"; else run brew install --cask "${f#*:}"; fi
done
if [ -f "$SB/helpers/icon_map.sh" ]; then ok "helpers/icon_map.sh"
else
  run mkdir -p "$SB/helpers"
  run curl -fsSL "https://github.com/kvndrsslr/sketchybar-app-font/releases/download/$APP_FONT_VERSION/icon_map.sh" -o "$SB/helpers/icon_map.sh"
fi

# ── 4. matugen (Material You palette generator) ──────────────────────
step "matugen"
if have matugen; then ok "matugen $(matugen --version 2>/dev/null | awk '{print $2}')"
else
  have cargo || run brew install rust
  note "Compiling matugen with cargo — takes a few minutes."
  run cargo install matugen
fi

# ── 5. Script permissions ────────────────────────────────────────────
step "Making scripts executable"
run chmod +x "$SB/sketchybarrc" "$CFG/borders/bordersrc"
for dir in "$SB/items" "$SB/plugins" "$SB/scripts" "$SB/helpers" "$CFG/scripts"; do
  [ -d "$dir" ] && run find "$dir" -name '*.sh' -exec chmod +x {} +
done
run mkdir -p "$HOME/.cache/sketchybar"

# ── 6. Menu bar ──────────────────────────────────────────────────────
step "Native menu bar → auto-hide"
if [ "$(defaults read NSGlobalDomain _HIHideMenuBar 2>/dev/null)" = 1 ]; then ok "already auto-hiding"
else
  run defaults write NSGlobalDomain _HIHideMenuBar -bool true
  run defaults write com.apple.controlcenter AutoHideMenuBarOption -int 0
  run open "x-apple.systempreferences:com.apple.ControlCenter-Settings.extension"
  note "System Settings → Menu Bar → 'Automatically hide and show the menu bar' → Always (macOS ignores the defaults write until you do)."
fi

# ── 7. Colours ───────────────────────────────────────────────────────
step "Generating the palette from the current wallpaper"
if [ "$DRY" -eq 1 ]; then
  printf '%s  $ %s%s\n' "$d" "$SB/scripts/wallpaper.sh --current" "$x"
elif "$SB/scripts/wallpaper.sh" --current >/dev/null 2>&1; then
  ok "colors.sh generated"
else
  note "Couldn't read the wallpaper (allow Terminal → System Events under Privacy → Automation). Using a fallback palette."
  matugen -c "$CFG/matugen/config.toml" color hex "#7c83dd" -t scheme-content -m dark -q && ok "fallback colors.sh"
fi

# ── 8. Services ──────────────────────────────────────────────────────
step "Starting services (and at login)"
for svc in sketchybar borders; do
  if brew services list 2>/dev/null | grep -qE "^$svc +started"; then run brew services restart "felixkratz/formulae/$svc"
  else run brew services start "felixkratz/formulae/$svc"; fi
done
if [ "$AERO" -eq 1 ] && [ -d /Applications/AeroSpace.app ]; then
  if pgrep -x AeroSpace >/dev/null; then run aerospace reload-config; else run open -a AeroSpace; fi
fi

# ── Done ─────────────────────────────────────────────────────────────
note "Privacy & Security → Accessibility: allow AeroSpace (workspaces + window management)."
note "Pomodoro notifications come from 'Script Editor' — allow them in Notifications."
note "blueutil may prompt for Bluetooth access the first time you toggle it from the control centre."
have tailscale || note "Tailscale isn't installed — the Wi-Fi popup's Tailscale row just shows 'off' until it is."
grep -q "LG ULTRAFINE" "$CFG/aerospace/aerospace.toml" 2>/dev/null && \
  note "aerospace.toml has a per-monitor top gap for 'LG ULTRAFINE' — rename it if your external display differs (aerospace list-monitors)."

printf '\n%sDone%s%s\n' "$g" "$([ "$DRY" -eq 1 ] && echo ' (dry run — nothing changed)')" "$x"
[ -n "$MANUAL" ] && printf '\n%sStill to do by hand:%s%s\n' "$b" "$x" "$MANUAL"
exit 0
