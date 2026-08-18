#!/usr/bin/env bash
# telegram-listener.sh — the dispatch layer.
# Long-polls Telegram; every inbound message becomes a fresh headless agent
# session run from the root of your context repo. See docs/SETUP.md.
#
# Requires: curl, python3, an agent CLI (default: claude), and
# ~/.config/iceberg/telegram.env containing:
#   BOT_TOKEN=123456:ABC...        # from @BotFather
#   ALLOWED_CHAT_ID=123456789      # YOUR chat id — the allowlist is not optional
#   CONTEXT_REPO=$HOME/my-context/context  # the folder containing 00-identity/ etc.

set -u
source "$HOME/.config/iceberg/telegram.env"
OFFSET_FILE="$HOME/.config/iceberg/offset"
AGENT_CMD="${AGENT_CMD:-claude}"
MAX_TURNS="${MAX_TURNS:-50}"

mkdir -p "$(dirname "$OFFSET_FILE")"

send() { # send <chat_id> <text>
  curl -s "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
    -d chat_id="$1" --data-urlencode text="$2" >/dev/null
}

while true; do
  OFFSET=$(cat "$OFFSET_FILE" 2>/dev/null || echo 0)
  UPDATES=$(curl -s --max-time 70 \
    "https://api.telegram.org/bot${BOT_TOKEN}/getUpdates?timeout=50&offset=${OFFSET}") || { sleep 5; continue; }

  echo "$UPDATES" | python3 -c '
import json, sys, base64
try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)
for u in data.get("result", []):
    m = u.get("message", {})
    text = m.get("text", "")
    # base64 the text so newlines/quotes survive the shell round-trip
    print(u["update_id"],
          m.get("chat", {}).get("id", ""),
          base64.b64encode(text.encode()).decode())' | \
  while read -r UPDATE_ID CHAT_ID TEXT_B64; do
    echo $((UPDATE_ID + 1)) > "$OFFSET_FILE"

    # The allowlist. Anyone can find your bot; only you may drive it.
    if [ "$CHAT_ID" != "$ALLOWED_CHAT_ID" ]; then
      continue
    fi

    TEXT=$(echo "$TEXT_B64" | base64 -d)
    [ -z "$TEXT" ] && continue

    REPLY=$(cd "$CONTEXT_REPO" && "$AGENT_CMD" -p \
      "$(cat 08-systems/dispatch-prompt.md)

---
Message from me, just now, via Telegram: $TEXT" \
      --max-turns "$MAX_TURNS" 2>&1 | tail -c 3800)

    send "$CHAT_ID" "${REPLY:-⚠️ empty reply — check the listener log}"
  done
done
