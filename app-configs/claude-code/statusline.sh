#!/bin/bash
# Shikki Sprint Status Line
input=$(cat)

# Model & context
MODEL=$(echo "$input" | jq -r '.model.display_name // "unknown"')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
COST=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')

# Context bar (20 chars wide)
BAR_W=20
FILLED=$((PCT * BAR_W / 100))
EMPTY=$((BAR_W - FILLED))
BAR=$(printf "%${FILLED}s" | tr ' ' '▓')$(printf "%${EMPTY}s" | tr ' ' '░')

# Color based on context usage
if [ "$PCT" -ge 80 ]; then
    CTX_COLOR="\033[31m"  # red
elif [ "$PCT" -ge 60 ]; then
    CTX_COLOR="\033[33m"  # yellow
else
    CTX_COLOR="\033[32m"  # green
fi
NC="\033[0m"

# Rate limits (subscription usage)
FIVE_H=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
WEEK=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
FIVE_H_RESET=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
WEEK_RESET=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')

# Helper: "Xd Yh" until ISO-8601 or epoch reset; falls back to "?" if unparseable
fmt_reset() {
    local raw="$1"
    [ -z "$raw" ] && { echo "?"; return; }
    local now reset diff d h m
    now=$(date +%s)
    if echo "$raw" | grep -qE '^[0-9]+$'; then
        reset="$raw"
    else
        reset=$(date -j -f "%Y-%m-%dT%H:%M:%S" "${raw%%.*}" "+%s" 2>/dev/null || date -d "$raw" +%s 2>/dev/null || echo "$now")
    fi
    diff=$((reset - now))
    if [ "$diff" -le 0 ]; then echo "now"; return; fi
    d=$((diff / 86400))
    h=$(((diff % 86400) / 3600))
    m=$(((diff % 3600) / 60))
    if [ "$d" -gt 0 ]; then
        echo "${d}d${h}h"
    elif [ "$h" -gt 0 ]; then
        echo "${h}h${m}m"
    else
        echo "${m}m"
    fi
}

LIMITS=""
if [ -n "$FIVE_H" ]; then
    FIVE_H_INT=$(printf '%.0f' "$FIVE_H")
    FIVE_H_LEFT=$((100 - FIVE_H_INT))
    RESET_STR=$(fmt_reset "$FIVE_H_RESET")
    if [ "$FIVE_H_INT" -ge 80 ]; then
        LIM_COLOR="\033[31m"
    elif [ "$FIVE_H_INT" -ge 60 ]; then
        LIM_COLOR="\033[33m"
    else
        LIM_COLOR="\033[32m"
    fi
    LIMITS="${LIM_COLOR}${FIVE_H_LEFT}% left ${RESET_STR}${NC}"
fi

if [ -n "$WEEK" ]; then
    WEEK_INT=$(printf '%.0f' "$WEEK")
    WEEK_LEFT=$((100 - WEEK_INT))
    WEEK_RESET_STR=$(fmt_reset "$WEEK_RESET")
    if [ "$WEEK_INT" -ge 80 ]; then
        WEEK_COLOR="\033[31m"
    elif [ "$WEEK_INT" -ge 60 ]; then
        WEEK_COLOR="\033[33m"
    else
        WEEK_COLOR="\033[32m"
    fi
    # If we have a reset countdown, use it; otherwise fall back to the legacy "7d" label
    if [ "$WEEK_RESET_STR" != "?" ] && [ "$WEEK_RESET_STR" != "now" ]; then
        LIMITS="${LIMITS:+$LIMITS | }${WEEK_COLOR}${WEEK_LEFT}% wk ${WEEK_RESET_STR}${NC}"
    else
        LIMITS="${LIMITS:+$LIMITS | }${WEEK_COLOR}${WEEK_INT}% wk${NC}"
    fi
fi

# Git info
DIR=$(echo "$input" | jq -r '.cwd // "."')
BRANCH=$(cd "$DIR" 2>/dev/null && git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "-")

# Worktree detection
WT_NAME=$(echo "$input" | jq -r '.worktree.name // empty')
if [ -n "$WT_NAME" ]; then
    WT_INFO=" wt:${WT_NAME}"
else
    WT_INFO=""
fi

# Lines changed this session
ADDED=$(echo "$input" | jq -r '.cost.total_lines_added // 0')
REMOVED=$(echo "$input" | jq -r '.cost.total_lines_removed // 0')

# Duration
DUR_MS=$(echo "$input" | jq -r '.cost.total_duration_ms // 0')
DUR_MIN=$((DUR_MS / 60000))

# Subagent count from session subagents/ directory (filesystem-derived; CC's
# statusline JSON contract has no native field for this).
#
# The folder comes from `transcript_path` (~/.claude/projects/<project>/<session>.jsonl):
# subagents live beside it in <session>/subagents. Deriving it from `.cwd`
# broke as soon as the session worked inside a worktree: the cwd slug no
# longer named the session's project folder, the count read 0 and the field
# vanished (2026-11-13). `.cwd` stays only as the fallback for an input
# without `transcript_path`.
SESSION_ID=$(echo "$input" | jq -r '.session_id // empty')
TRANSCRIPT=$(echo "$input" | jq -r '.transcript_path // empty')
AGENT_COUNT=0
if [ -n "$TRANSCRIPT" ]; then
    SUBAGENT_DIR="${TRANSCRIPT%.jsonl}/subagents"
elif [ -n "$SESSION_ID" ]; then
    PROJECT_SLUG=$(echo "$DIR" | sed 's|[/.]|-|g')
    SUBAGENT_DIR="${HOME}/.claude/projects/${PROJECT_SLUG}/${SESSION_ID}/subagents"
fi
[ -n "${SUBAGENT_DIR:-}" ] && [ -d "$SUBAGENT_DIR" ] && AGENT_COUNT=$(find "$SUBAGENT_DIR" -name '*.jsonl' 2>/dev/null | wc -l | tr -d ' ')
AGENTS_FRAG=""
[ "$AGENT_COUNT" -gt 0 ] && AGENTS_FRAG=" | agents:${AGENT_COUNT}"

# Line 1: Context bar + usage + model + cost + duration + rate limits + agents
if [ -n "$LIMITS" ]; then
    echo -e "${CTX_COLOR}${BAR}${NC} ${PCT}% | ${MODEL} | \$${COST} | ${DUR_MIN}m | ${LIMITS}${AGENTS_FRAG}"
else
    echo -e "${CTX_COLOR}${BAR}${NC} ${PCT}% | ${MODEL} | \$${COST} | ${DUR_MIN}m${AGENTS_FRAG}"
fi

# Line 2: Branch + lines + worktree
echo -e "\033[36m${BRANCH}${NC}${WT_INFO} | +${ADDED}/-${REMOVED}"
