# Claude Code — one-step API key setup

Point Claude Code at an Anthropic API key that's funded with credits, so usage
is billed to that key — **with no setup prompts and no "yes/no" approval step**.

After running the script once, you just type `claude` and it works.

## Use it

```bash
git clone <this-repo-url> claude-key-setup
cd claude-key-setup
bash setup.sh
```

(or if you already have the folder: `cd claude-key-setup && bash setup.sh`)

It will ask you to paste your API key (the one starting with `sk-ant-`). The
input is hidden as you type. That's the only step.

Then:

```bash
claude
```

No "Do you want to use this API key?" prompt — it just uses the key.

## Why there's no yes/no prompt

The usual advice is to set the `ANTHROPIC_API_KEY` environment variable. That
works, but Claude Code then asks you once to **approve** the key (the yes/no
screen), because an env-var key could be anything.

This script instead uses Claude Code's `apiKeyHelper` setting — a tiny script
that hands Claude Code the key on demand. Keys from a helper are used
**silently**, and they **take precedence over a logged-in Claude.ai
subscription**, so everything bills to the API credits.

## What it changes (all under `~/.claude/`)

| File | Purpose |
|------|---------|
| `~/.claude/anthropic-api-key` | your key, readable only by you (`chmod 600`) |
| `~/.claude/api-key-helper.sh` | prints the key when Claude Code asks for it |
| `~/.claude/settings.json` | gets `"apiKeyHelper"` pointed at that helper (existing settings are kept) |

Nothing is committed to git, and the key never leaves your machine.

## One gotcha

If you previously added `export ANTHROPIC_API_KEY=...` to your `~/.zshrc` /
`~/.bashrc` (e.g. from earlier instructions), **remove that line** — an env var
overrides this setup and brings the approval prompt back. The script warns you
if it finds one.

## Undo

```bash
bash uninstall.sh
```

Removes the key, the helper, and the setting. Claude Code goes back to your
normal login.

## Check it's billing the API key

Inside Claude Code, run `/status` — it shows the active auth method. You can
also watch credit usage on the [Anthropic Console](https://console.anthropic.com/).
