# Setup — zero to texting your agent in ~30 minutes

## Prerequisites
- A machine that stays on (a Mac mini/Studio, an old laptop, a home server).
- An agent CLI with file + shell tool access. We use [Claude Code](https://claude.com/claude-code); `claude -p "<prompt>"` runs a headless session. Any equivalent harness works — set `AGENT_CMD` in the env file.
- `curl` and `python3` on the PATH.

## 1. Make this repo yours (private!)

```bash
git clone https://github.com/producthackerai/iceberg-starter my-context
cd my-context
rm -rf .git && git init
git add -A && git commit -m "day zero"
# push to a PRIVATE remote — this repo will contain your life
```

Fill in `context/00-identity/about-me.md` first. Twenty honest minutes here is
worth more than any amount of tooling.

## 2. Create the Telegram bot

1. Message [@BotFather](https://t.me/BotFather) → `/newbot` → copy the token.
2. Send your new bot any message.
3. Find your chat id:
   ```bash
   curl -s "https://api.telegram.org/bot<TOKEN>/getUpdates" | python3 -m json.tool | grep -A2 '"chat"'
   ```

## 3. Configure

```bash
mkdir -p ~/.config/iceberg
cat > ~/.config/iceberg/telegram.env <<'EOF'
BOT_TOKEN=123456:ABC-your-token
ALLOWED_CHAT_ID=123456789
CONTEXT_REPO=/Users/YOU/my-context/context
# AGENT_CMD=claude        # override if you use a different harness
EOF
chmod 600 ~/.config/iceberg/telegram.env
chmod +x bin/telegram-listener.sh
```

The token lives in `~/.config`, never in the repo. The allowlist is not
optional — anyone can discover your bot's username.

## 4. First run (foreground)

```bash
./bin/telegram-listener.sh
```

Text your bot: `shopping: add coffee beans`. You should see the item appear in
`context/02-life/shopping-list.md`, a commit land, and a reply arrive on your
phone. Debug here in the foreground until that loop is smooth.

## 5. Keep it alive

macOS: edit the paths in `launchd/com.iceberg.listener.plist`, then:

```bash
cp launchd/com.iceberg.listener.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.iceberg.listener.plist
```

Linux: a systemd user service with `Restart=always` is the same idea.

## 6. Add your first proactive job

Copy `launchd/com.iceberg.morning-briefing.plist`, write
`context/08-systems/briefing-prompt.md` (what to read, what to say, and the
instruction to stay silent when there's nothing to say), load it, and you have
a system that talks first.

## 7. Iterate

Two-week rule: delete protocols you didn't use; turn the thing you kept doing
manually into the next protocol file + routing-table row. That loop is the
product.
