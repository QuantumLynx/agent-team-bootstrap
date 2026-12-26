# Commands
- Check: `bash scripts/check.sh` (the Stop hook runs it, so a failing draft cannot be reported as done)

# Done means
- The task in SPEC.md is met, the check passes, and the reviewer has no open gaps.
- A person approves anything published, merged or deployed, because it cannot be taken back.

# Gotchas
- SPEC.md and scripts/check.sh are read-only for you, so the target cannot move mid-run.
