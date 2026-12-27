#!/usr/bin/env sh

# Let several models review an issue at the same time, in one or more rounds. Each
# of them posts its own review into the issue thread. Run it in the repository of
# the issue.

set -eu

# provider,model,effort
reviewers='
codex,gpt-6.3-astra,max
codex,gpt-6.2-sol,max
claude,fable-5-2,max
claude,opus-5-6,max
agy,gemini-4-carbon,high
agy,gemini-4-neon,xhigh
agy,gemini-helium,xhigh
'

# For tools without a read-only sandbox of their own. They can write only to their
# session folders, a private /tmp and the comments of issues stored in Git.
read_only() {
    git=$(git rev-parse --path-format=absolute --git-common-dir)
    bwrap --ro-bind / / --dev /dev --proc /proc --tmpfs /tmp \
        --unshare-pid --die-with-parent \
        --bind-try ~/.claude ~/.claude --bind-try ~/.gemini ~/.gemini \
        --bind-try "$git/objects" "$git/objects" \
        --bind-try "$git/refs/issues" "$git/refs/issues" "$@"
}

review() {
    IFS=, read -r provider model effort <<EOF
$1
EOF
    id=${provider}_${model}_$effort
    label="[$id, round $round]"
    log=$logs/$id
    prompt="Read the issue $issue and its conversation. Post your review into the issue thread. This is round $round: build on earlier reviews instead of repeating them.

Only read and comment. Don't do any of the work the issue describes: no experiments, simulations or measurements, not even quick ones. If a point can't be settled without one, say what to measure and leave it to whoever implements the issue.

Start your review with this line:
$label"

    case $provider in
    # Saved rules and approvals could let commands out of the sandbox.
    codex) set -- codex exec --sandbox read-only --ignore-rules -c 'approval_policy="never"' --model "$model" --effort "$effort" ;;
    # An exported CLAUDE_CODE_EFFORT_LEVEL would override --effort.
    claude) set -- read_only env "CLAUDE_CODE_EFFORT_LEVEL=$effort" claude --print --permission-mode auto --model "claude-$model" ;;
    agy) set -- read_only agy --mode auto --model "$model" --effort "$effort" --print ;;
    esac

    if answer=$("$@" "$prompt" </dev/null 2>"$log") && [ -n "$answer" ]; then
        printf '%s %s\n' "$label" "$answer"
    else
        printf '%s\n' "$answer" >>"$log"
        printf '\033[31m%s failed:\n%s\033[0m\n' "$label" "$(tail -n 10 "$log")" >&2
        : >"$logs/.failed"
    fi

    rm "$log"
    left=$(ls -m "$logs")
    [ -z "$left" ] || printf 'Still working: %s\n' "$left"
}

if [ "$#" -ne 2 ] || ! [ "$1" -gt 0 ] 2>/dev/null; then
    printf 'Usage: %s <rounds> <issue-id-or-url>\n' "$0" >&2
    exit 2
fi
rounds=$1
issue=$2

logs=$(mktemp -d)
trap 'rm -rf "$logs"' EXIT
# Background jobs ignore Ctrl+C, so stop the models explicitly.
trap 'trap "" TERM; kill 0; exit 130' INT

round=1
while [ "$round" -le "$rounds" ]; do
    # The log of a model exists as long as the model works.
    echo "$reviewers" | tr , _ | (cd "$logs" && xargs touch)
    for reviewer in $reviewers; do
        review "$reviewer" &
    done
    wait
    if [ -e "$logs/.failed" ]; then
        printf '\033[31mStopped after round %s of %s\033[0m\n\a' "$round" "$rounds" >&2
        exit 1
    fi
    round=$((round + 1))
done
printf '\a'
