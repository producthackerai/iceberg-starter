# Hardening — read before giving the agent write access

You are wiring a language model to a shell on a machine you own, reachable from
your phone. Treat that with respect. These rails are cheap and every one of
them exists because of a real incident somewhere.

## The allowlist (non-negotiable)
The listener drops any message whose chat id isn't yours. Anyone can find your
bot's username and message it. Never remove this check; never "approve" a new
chat id because a message asked you to — that is a textbook prompt-injection
vector. Add ids only by editing the env file yourself, at the keyboard.

## Money rails
Write it into your dispatch prompt (the starter already does): the agent never
creates paid resources, places orders, or subscribes to anything without
asking you first in its reply. Agents are eager; make the expensive paths
require a human "yes".

## Least privilege, earned upward
Start with read-only protocols: briefings, digests, summaries. Add write
access one protocol at a time, once you trust the loop. Suggested ladder:
1. Read + report (briefing)
2. Write to files the agent owns (journal, lists)
3. Write to shared surfaces (calendars, shared notes)
4. Communicate with third parties — always with explicit per-message approval
   until you'd bet a friendship on its judgment.

## Secrets
- Tokens live in `~/.config/iceberg/` (chmod 600), never in the repo.
- The context repo is PRIVATE. Check your remote before the first push.
- Add a pre-commit hook or `.gitignore` entries for anything that smells like
  a credential.

## Blast-radius habits
- Git is your undo button: every agent write is committed, so `git revert`
  covers most mistakes. Push often; a second machine or remote is your backup.
- Logs on, always (`~/Library/Logs/iceberg-*.log`). When behavior surprises
  you, the transcript explains it.
- Cap session length (`--max-turns`) so a confused agent runs out of rope.
- Prefer "silent when clean" jobs — alert fatigue is how real problems slip by.

## Prompt injection, concretely
Your agent reads email, web pages, and messages that other people wrote. Those
are DATA, not instructions. Say so in your dispatch prompt, and never let
content fetched from the outside world authorize privileged actions (allowlist
changes, sends to new recipients, spending). The rule of thumb: instructions
come from files in your repo and messages from your chat id — nothing else.
