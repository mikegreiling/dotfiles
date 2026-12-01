#!/bin/bash

# Jira Ticket Detection Script
# Extracts JIRA ticket from Claude transcript file
# 
# Usage: ./find-jira-ticket.sh [--limit N] <transcript_file_path> [current_dir]
#
# Options:
#   --limit N    Process only the last N user prompts (default: 25)
#
# Priority:
# 1. Most frequent JIRA pattern from user prompts
# 2. Most recent JIRA pattern from user prompts (if tied frequency)  
# 3. JIRA pattern from git branch (fallback, defaults to current working directory)

# Function to find JIRA ticket with smart user-prompt focused detection
find_jira_ticket() {
    local transcript_path="$1"
    local current_dir="$2"
    local prompt_limit="$3"
    # Hopper keys first (the tracker since 2026-12-01: F00- fp, GLO- glob, FEC- fe-core, BUG- bugs, DEV- devops, PAM- payments,
    # MRM- mr-machine, HOP- hopper, FOG- forge, BCP- plugins, B00- bp, S00- sp), then the old Jira keys.
    local jira_pattern='(DEVOPS|BUGS|GLOB|F00|GLO|FEC|BUG|DEV|PAM|MRM|HOP|FOG|BCP|B00|S00|FP|BP|SPR|SP|MULA|TBD|ZRO|WRH)-[0-9]{1,5}'
    
    # First, try to extract JIRA patterns from user prompts in transcript
    if [[ -f "$transcript_path" ]]; then
        local user_jira_patterns=""
        
        # Calculate approximate lines to tail based on prompt limit
        # Estimate ~12 lines per user prompt (conservative estimate including tool calls, responses, etc.)
        local tail_lines=$((prompt_limit * 12))
        
        # Parse transcript and extract user message content, limiting to recent lines
        while IFS= read -r line; do
            [[ -z "$line" ]] && continue
            
            # Check if this line is a user message
            if echo "$line" | jq -e 'select(.type == "user")' >/dev/null 2>&1; then
                local text_content=""
                
                # Handle both string and array content formats
                if echo "$line" | jq -e '.message.content | type == "string"' >/dev/null 2>&1; then
                    text_content=$(echo "$line" | jq -r '.message.content' 2>/dev/null)
                elif echo "$line" | jq -e '.message.content | type == "array"' >/dev/null 2>&1; then
                    text_content=$(echo "$line" | jq -r '
                        .message.content[]? 
                        | select(.type == "text") 
                        | .text
                    ' 2>/dev/null | tr '\n' ' ')
                fi
                
                # Skip tool results, system messages, and bash command input/output
                if [[ -n "$text_content" ]] && ! [[ "$text_content" =~ ^[\<\[]?tool_(use_)?result|^\[Request\ interrupted|^Caveat:.*local\ commands|^\<(local-command|command-|bash-).*\>|^\(no\ content\)$ ]]; then
                    user_jira_patterns+="$text_content "
                fi
            fi
        done < <(tail -n "$tail_lines" "$transcript_path")
        
        # Find most frequent JIRA pattern from user messages
        if [[ -n "$user_jira_patterns" ]]; then
            local most_frequent=$(echo "$user_jira_patterns" | grep -oE "$jira_pattern" | sort | uniq -c | sort -nr | head -1 | awk '{print $2}')
            if [[ -n "$most_frequent" ]]; then
                echo "$most_frequent"
                return
            fi
        fi
    fi
    
    # Fallback: Check current git branch
    if git -C "$current_dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        local branch=$(git -C "$current_dir" symbolic-ref --quiet --short HEAD 2>/dev/null)
        if [[ -n "$branch" ]]; then
            local ticket=$(echo "$branch" | grep -oE "$jira_pattern" | head -1)
            if [[ -n "$ticket" ]]; then
                echo "$ticket"
                return
            fi
        fi
    fi
    
    # No ticket found
    echo ""
}

# Parse command line arguments
prompt_limit=25  # Default limit
transcript_path=""
current_dir=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --limit)
            if [[ -n "$2" && "$2" =~ ^[0-9]+$ ]]; then
                prompt_limit="$2"
                shift 2
            else
                echo "Error: --limit requires a positive integer" >&2
                exit 1
            fi
            ;;
        *)
            if [[ -z "$transcript_path" ]]; then
                transcript_path="$1"
            elif [[ -z "$current_dir" ]]; then
                current_dir="$1"
            else
                echo "Error: Too many arguments" >&2
                exit 1
            fi
            shift
            ;;
    esac
done

# Main script logic
if [[ -z "$transcript_path" ]]; then
    echo "Usage: $0 [--limit N] <transcript_file_path> [current_dir]" >&2
    echo "  --limit N: Process only the last N user prompts (default: 25)" >&2
    echo "  transcript_file_path: Path to Claude transcript file" >&2
    echo "  current_dir: Optional directory for git branch fallback (defaults to current working directory)" >&2
    exit 1
fi

current_dir="${current_dir:-$(pwd)}"

# Check if transcript file exists
if [[ ! -f "$transcript_path" ]]; then
    echo "Error: Transcript file '$transcript_path' not found" >&2
    exit 1
fi

# Check if jq is available
if ! command -v jq >/dev/null 2>&1; then
    echo "Error: jq is required but not installed" >&2
    exit 1
fi

# Find and output the JIRA ticket
ticket=$(find_jira_ticket "$transcript_path" "$current_dir" "$prompt_limit")
echo "$ticket"