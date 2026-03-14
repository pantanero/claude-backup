#!/usr/bin/env bash
input=$(cat)

# --- Extract fields from JSON ---
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')
model=$(echo "$input" | jq -r '.model.display_name // ""')
session_id=$(echo "$input" | jq -r '.session_id // ""')
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
total_input=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
total_output=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')

# --- Last folder name ---
last_folder=$(basename "$cwd")

# --- Git branch (skip optional locks to avoid contention) ---
git_branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null)

# --- Progress bar (20 chars wide) ---
if [ -n "$used" ] && [ "$used" != "null" ]; then
  used_int=$(printf '%.0f' "$used")
  filled=$(( used_int * 20 / 100 ))
  empty=$(( 20 - filled ))
  bar=""
  for ((i=0; i<filled; i++)); do bar="${bar}█"; done
  for ((i=0; i<empty; i++));  do bar="${bar}░"; done
else
  used_int=0
  bar="░░░░░░░░░░░░░░░░░░░░"
fi

# --- Approximate cost (USD) using rough per-token pricing ---
# Blended estimate: ~$0.40/M input tokens, ~$1.60/M output tokens (covers Haiku/Sonnet range)
cost=$(awk -v ti="$total_input" -v to="$total_output" \
  'BEGIN { printf "%.2f", (ti * 0.0000004) + (to * 0.0000016) }')

# --- Session elapsed time ---
session_time=""
if [ -n "$session_id" ]; then
  ts_file="/tmp/claude_session_${session_id}.ts"
  if [ ! -f "$ts_file" ]; then
    date +%s > "$ts_file"
  fi
  start_ts=$(cat "$ts_file")
  now_ts=$(date +%s)
  elapsed=$(( now_ts - start_ts ))
  h=$(( elapsed / 3600 ))
  m=$(( (elapsed % 3600) / 60 ))
  s=$(( elapsed % 60 ))
  if [ "$h" -gt 0 ]; then
    session_time=$(printf '%dh%02dm' "$h" "$m")
  else
    session_time=$(printf '%dm%02ds' "$m" "$s")
  fi
fi

# --- Assemble status line ---
# [Model Name] 📁 last-folder | 🌿 branch  █████░░░░░ 42% | $0.08 | 🕐 0m30s

parts=""

# Model
if [ -n "$model" ]; then
  parts="[${model}]"
fi

# Directory
parts="${parts} 📁 ${last_folder}"

# Git branch
if [ -n "$git_branch" ]; then
  parts="${parts} | 🌿 ${git_branch}"
fi

# Progress bar + percentage
parts="${parts}  ${bar} ${used_int}%"

# Cost
parts="${parts} | \$${cost}"

# Session time
if [ -n "$session_time" ]; then
  parts="${parts} | 🕐 ${session_time}"
fi

printf '%s' "$parts"
