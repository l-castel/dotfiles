#!/usr/bin/env bash
set -euo pipefail

DIRS=(
  "$HOME/documents/textbooks"
  "$HOME/Documents/cs"
)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/skim-themes.sh"

SIOYEK=sioyek
if ! command -v sioyek >/dev/null 2>&1 && [[ -x "/Applications/sioyek.app/Contents/MacOS/sioyek" ]]; then
  SIOYEK="/Applications/sioyek.app/Contents/MacOS/sioyek"
fi

if [[ $# -eq 1 ]]; then
  selected=$1
else
  selected=$(fd . "${DIRS[@]}" --max-depth=4 --extension="djvu" --extension="epub" --extension="pdf" --full-path --base-directory "$HOME" |
    sed "s|^$HOME/||" |
    sort -uf |
    sk "${SKIM_THEME_PDF[@]}")

  [[ $selected ]] && selected="$HOME/$selected"
fi

[[ -n "$selected" ]] || exit 0

if [[ -n "${TMUX:-}" ]]; then
  tmux new-window -d "exec $(printf '%q' "$SIOYEK") $(printf '%q' "$selected")"
else
  exec "$SIOYEK" "$selected"
fi
