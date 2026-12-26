# agent-team-bootstrap

A small Claude Code baseline for research and writing tasks: the main session plans and writes, a researcher finds facts, a reviewer checks. It is not set up for building apps; do that in a separate, watched session.

## Requirements
Claude Code (tested on 2.1.358), `git`, `jq`, `shasum`. Tested on macOS only.

## Start a task
```bash
git clone https://github.com/QuantumLynx/agent-team-bootstrap.git my-task
cd my-task
```
1. Edit SPEC.md: set `ID:` and replace `TASK: (none)` with your task.
2. Run `claude`, accept the trust prompt, then run `/hooks`.
3. Run `/content-playbook`.
4. Once it works while you watch, use `./run.sh`.

This repository is public. Never push a filled-in SPEC.md to it. Drafts, reports and logs are ignored by git.

## Unattended runs
- `run.sh` passes only if the reviewer's last verdict is PASS on the exact final draft. Passed reports go to `reports/<id>/`; logs go to `logs/`.
- A PASS is the model's judgment. Check key sources before you spend or invest money.
- Keep nothing sensitive in this folder: a hostile web page could steer an agent into sending it out.
- `run.sh` ignores your user settings and `ANTHROPIC_BASE_URL`.
- `/sandbox` limits shell commands only; `run.sh` has no shell.
