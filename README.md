# 🧊 iceberg-starter

The minimal skeleton for a personal AI system that **actually changes what you do** —
not another demo you abandon in two weeks.

Companion repo to the post: **[The Iceberg: How to Make AI Tools That Actually Work](https://onlydata.club/blog/the-iceberg)**.

## The idea in one paragraph

The visible part of a working personal AI system (a bot you text) is tiny. The part
that makes it real is under the waterline: a **context repo** of plain markdown files,
a **dispatch listener** that turns phone messages into agent sessions, **protocol files**
whose header comments are the program, **boring cron** for anything proactive, and
**written rules** for what "done" means. This repo is that skeleton, ready to clone.

## What's in the box

```
iceberg-starter/
├── context/                  # your life as plain files — the foundation
│   ├── 00-identity/about-me.md
│   ├── 01-work/pipeline.md
│   ├── 02-life/shopping-list.md      # a real protocol file, ready to use
│   ├── 07-journal/                   # one file per day, agent-appendable
│   └── 08-systems/dispatch-prompt.md # the routing prompt for every session
├── bin/
│   └── telegram-listener.sh  # long-polls Telegram → spawns an agent per message
├── launchd/
│   ├── com.iceberg.listener.plist    # keep the listener alive (macOS)
│   └── com.iceberg.morning-briefing.plist  # example scheduled job
└── docs/
    ├── SETUP.md              # 0 → texting your agent in ~30 minutes
    └── HARDENING.md          # allowlists, money rails, least privilege
```

## Quickstart

1. **Clone this as YOUR private context repo** (don't fork publicly — it will contain your life):
   ```bash
   git clone https://github.com/producthackerai/iceberg-starter my-context
   cd my-context && rm -rf .git && git init && git commit -am "day zero"
   ```
2. **Fill in `context/00-identity/about-me.md`** — 20 minutes, brutally honest, plain prose.
3. **Install an agent CLI** with tool access. We use [Claude Code](https://claude.com/claude-code) (`claude -p` for headless sessions). Any harness that can read files and run shell works.
4. **Make a Telegram bot** — talk to [@BotFather](https://t.me/BotFather), get a token, get your own chat id (message the bot, then check `getUpdates`).
5. **Configure + run the listener** — see [docs/SETUP.md](docs/SETUP.md).
6. **Text it** `shopping: add coffee` and watch the protocol file change and get committed.

## The rules that keep it alive

These are lessons, not options — every one was learned by a dead prototype:

- **Files over databases.** Plain markdown + git is the only memory that compounds across model generations.
- **The phone is the interface.** If it needs a laptop, it's already dead.
- **Protocols, not features.** Behavior lives in English at the top of the file it governs. Fixing behavior = editing text.
- **Boring cron, not clever agents.** The agent decides *what*; a scheduler decides *when*. Silent when clean.
- **Write down what "done" means.** Propagation rules prevent the slow desync that kills trust.
- **Allowlist + money rails first.** See [docs/HARDENING.md](docs/HARDENING.md) before you give anything write access.
- **Iterate on what you actually use.** Two-week rule: unused protocols get deleted, repeated manual work becomes the next protocol.

## License

MIT. Built by [Cam Fortin](https://onlydata.club/blog) / Product Hacker.
