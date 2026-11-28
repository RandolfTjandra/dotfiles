#!/bin/sh
# PreToolUse hook: inside Rex, worktree work moves to a new Rex tab with its own
# Claude session instead of switching this session into a worktree.
# Bypass for a single git command: prefix it with WORKTREE_IN_PLACE=1.
[ -n "${REX_SERVER:-}" ] || exit 0
input=$(cat)
tool=$(printf '%s' "$input" | jq -r '.tool_name // empty')
case $tool in
  EnterWorktree) ;;
  Bash)
    cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty')
    case $cmd in *WORKTREE_IN_PLACE=1*) exit 0 ;; esac
    printf '%s' "$cmd" | grep -Eq '(^|[;&|(`[:space:]])git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+worktree[[:space:]]+add([[:space:]]|$)' || exit 0
    ;;
  *) exit 0 ;;
esac
reason="You're running in Rex, where worktree work gets its own tab and its own Claude session. Don't create or enter a worktree in this session. Instead:
1. Pick a short worktree name (letters, digits, . _ -).
2. Write a self-contained handoff prompt for a fresh Claude that has none of this conversation: the goal, the relevant files and what you've found, the user's decisions and constraints, and the exact next step. Tell it that it is already inside its new worktree.
3. From inside the repository, run:
   ~/.claude/bin/worktree-tab NAME <<'HANDOFF'
   <handoff prompt>
   HANDOFF
4. Tell the user the work continues in the new Rex tab named NAME, and stop working on that task here.
Only if the user explicitly asked to keep the worktree in this session, rerun the git command prefixed with WORKTREE_IN_PLACE=1."
jq -n --arg r "$reason" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
