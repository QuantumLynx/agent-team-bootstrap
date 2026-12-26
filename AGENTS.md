# Commands
- Check: `bash scripts/check.sh`. Claude Code runs it from a Stop hook. In Cursor, run it yourself before reporting done.

# Done means
- The task in SPEC.md is met, the check passes, and the reviewer has no open gaps.
- A person approves anything published, merged or deployed, because it cannot be taken back.

# Gotchas
- SPEC.md and scripts/check.sh are read-only for you, so the target cannot move mid-run.
