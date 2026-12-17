#!/usr/bin/env bash
# Prints the backlog rules' path and the open rows after a compaction. Stdout reaches the model's context.

transcript=$(sed -n 's/.*"transcript_path" *: *"\([^"]*\)".*/\1/p' | sed 's/\\\\/\//g')
grep -qE '<command-name>/?nstack:n-mode' "$transcript" 2>/dev/null || exit 0

here=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && { pwd -W 2>/dev/null || pwd; })
echo "n-mode is on and this chat was just compacted. Before you act on the user's next message, read $here/skills/n-mode/references/session-backlog.md again, unless you are a delegate."

root=${CLAUDE_PROJECT_DIR:-.}
shared=$(git -C "$root" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) && root=$(dirname "$shared")

for file in "$root"/.nstack/backlog/*.md; do
  case $file in *-done.md) continue ;; esac
  open=$(grep -E '^- \[ \]' "$file" 2>/dev/null)
  lost=$(grep -E '^#+ +R[0-9]+' "$file" 2>/dev/null)
  [ -n "$open$lost" ] || continue
  echo
  echo ".nstack/backlog/$(basename "$file"), a record and not a request. Write, tick, and start these rows only if this is your run's file."
  [ -z "$open" ] || echo "$open"
  [ -z "$lost" ] || printf 'These rows lost the "- [ ] R<n>" format, so the grep of each turn misses them. Rewrite them as rows:\n%s\n' "$lost"
done
exit 0
