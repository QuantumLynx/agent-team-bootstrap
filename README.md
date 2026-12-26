# agent-team-bootstrap

A small baseline for research and writing tasks in Claude Code or Cursor: the main session plans and writes, a researcher finds facts, a reviewer checks. It is not set up for building apps; do that in a separate, watched session.

## Requirements
`git`, `jq`, `shasum`, and Claude Code (tested on 2.1.358) or Cursor (tested with `cursor-agent` 2026.11.22). Tested on macOS only.

## Start a task
```bash
git clone https://github.com/QuantumLynx/agent-team-bootstrap.git my-task
cd my-task
```
Edit SPEC.md: set `ID:` and replace `TASK: (none)` with your task. Then:

- **Claude Code:** run `claude`, accept the trust prompt, run `/hooks`, then `/content-playbook`.
- **Cursor:** open the folder, trust it, and type `/content-playbook` in Agent chat.

Once it works while you watch, use `./run.sh`. It needs Claude Code, also when you start it from Cursor's terminal.

This repository is public. Never push a filled-in SPEC.md to it. Drafts, reports and logs are ignored by git.

## What differs in Cursor
| | Claude Code | Cursor |
|---|---|---|
| Draft check before finishing | Stop hook | Not enforced: run `bash scripts/check.sh` |
| Reviewer verdict gate | Enforced by `run.sh` | Not available |
| File writes | Deny rules | File tools write only in `output/`; shell and MCP are not covered, so keep command approval on |
| Reviewer tools | Limited to reading and fetching | Read-only, otherwise inherits tools |
| `PREVIOUS: yes` | `run.sh` supplies the last passed report | Use `run.sh` |

## Unattended runs
- `run.sh` passes only if the reviewer's last verdict is PASS on the exact final draft. Passed reports go to `reports/<id>/`; logs go to `logs/`.
- A PASS is the model's judgment. Check key sources before you spend or invest money.
- Keep nothing sensitive in this folder: a hostile web page could steer an agent into sending it out.
- `run.sh` ignores your user settings and `ANTHROPIC_BASE_URL`.
- `/sandbox` limits shell commands only; `run.sh` has no shell.
