#!/usr/bin/env bash
# Calibre auto-add hook: convert EPUB to AZW3 and send to Kindle via email
#
# SETUP:
# 1. In Calibre: Preferences → Sharing books by email → configure your
#    SMTP server and Kindle address (@kindle.com)
# 2. In Calibre: Preferences → Adding books → Automatic adding →
#    "Run a program after each book is auto-added"
#    Set to: /path/to/kindle_auto_send.sh "{filepath}"
# 3. chmod +x /path/to/kindle_auto_send.sh
# 4. Fill in FROM, TO, and SMTP settings below

# ── Configure these ──────────────────────────────────────────────────────────
FROM="your@email.com"
TO="your@kindle.com"
SMTP_HOST="smtp.gmail.com"          # or smtp.fastmail.com, etc.
SMTP_PORT="587"
SMTP_USER="your@email.com"
SMTP_PASSWORD="your-app-password"   # use an app password, not your main password
# ─────────────────────────────────────────────────────────────────────────────

CALIBRE="/Applications/calibre.app/Contents/MacOS"
LOG="$HOME/Library/Logs/kindle_auto_send.log"
TMP_DIR="$(mktemp -d)"
BOOK_PATH="$1"

cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> "$LOG"; }

if [[ -z "$BOOK_PATH" ]]; then
  log "ERROR: no book path provided"
  exit 1
fi

BASENAME="$(basename "$BOOK_PATH")"
EXT="${BASENAME##*.}"
log "Received: $BASENAME"

# Convert to AZW3 if it's an EPUB (Kindle's best format)
if [[ "${EXT,,}" == "epub" ]]; then
  CONVERTED="$TMP_DIR/${BASENAME%.epub}.azw3"
  log "Converting to AZW3..."
  "$CALIBRE/ebook-convert" "$BOOK_PATH" "$CONVERTED" \
    --output-profile kindle_pw3 \
    >> "$LOG" 2>&1
  if [[ $? -ne 0 ]]; then
    log "ERROR: conversion failed"
    exit 1
  fi
  SEND_PATH="$CONVERTED"
else
  # Already a Kindle-compatible format (MOBI, AZW3, PDF)
  SEND_PATH="$BOOK_PATH"
fi

SEND_BASENAME="$(basename "$SEND_PATH")"
log "Sending $SEND_BASENAME to $TO..."

# Build a minimal email with attachment and pipe to calibre-smtp
python3 - "$SEND_PATH" "$SEND_BASENAME" << PYEOF
import sys, os, smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.base import MIMEBase
from email.mime.text import MIMEText
from email import encoders

filepath = sys.argv[1]
filename = sys.argv[2]

msg = MIMEMultipart()
msg['From'] = "$FROM"
msg['To'] = "$TO"
msg['Subject'] = "convert"   # Amazon ignores subject; "convert" triggers old personal docs

with open(filepath, 'rb') as f:
    part = MIMEBase('application', 'octet-stream')
    part.set_payload(f.read())
    encoders.encode_base64(part)
    part.add_header('Content-Disposition', f'attachment; filename="{filename}"')
    msg.attach(part)

try:
    with smtplib.SMTP("$SMTP_HOST", $SMTP_PORT) as s:
        s.starttls()
        s.login("$SMTP_USER", "$SMTP_PASSWORD")
        s.sendmail("$FROM", "$TO", msg.as_string())
    print("Sent OK")
except Exception as e:
    print(f"ERROR: {e}", file=sys.stderr)
    sys.exit(1)
PYEOF

if [[ $? -eq 0 ]]; then
  log "Done: $SEND_BASENAME"
else
  log "ERROR: send failed for $SEND_BASENAME"
  exit 1
fi
