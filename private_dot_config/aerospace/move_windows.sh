#!/usr/bin/env bash

export PATH="$HOME/.local/bin:$PATH"

if ! command -v aerospace &> /dev/null; then
    echo "Error: aerospace CLI not found in PATH."
    exit 1
fi

# Query Brave via AppleScript to classify each Brave window based on ALL its tabs.
# Outputs lines formatted as: <TARGET_WORKSPACE>|<ACTIVE_TAB_TITLE>
brave_windows=$(osascript -e '
tell application "System Events"
    if not (exists process "Brave Browser") then return ""
end tell

tell application "Brave Browser"
    set output to ""
    repeat with w in windows
        set targetWs to "0"
        repeat with t in tabs of w
            set tabTitle to title of t
            set tabUrl to URL of t
            if tabTitle contains "Spotify" or tabUrl contains "open.spotify.com" then
                set targetWs to "A"
                exit repeat
            else if tabTitle contains "Google Calendar" or tabUrl contains "calendar.google.com" then
                set targetWs to "C"
                exit repeat
            end if
        end repeat
        set activeTitle to title of active tab of w
        set output to output & targetWs & "|" & activeTitle & linefeed
    end repeat
    return output
end tell
')

# Store Brave window mappings in temporary parallel arrays (compatible with macOS default Bash 3.2)
brave_targets=()
brave_titles=()
while IFS='|' read -r ws title; do
    [[ -z "$ws" ]] && continue
    brave_targets+=("$ws")
    brave_titles+=("$title")
done <<< "$brave_windows"

# Iterate through all AeroSpace windows and move them
aerospace list-windows --all --format '%{window-id}|%{app-name}|%{window-title}' | while IFS='|' read -r window_id app_name window_title; do
    app_lower=$(echo "$app_name" | tr '[:upper:]' '[:lower:]')

    if [[ "$app_lower" == *"brave"* ]]; then
        assigned_ws="0"
        for i in "${!brave_titles[@]}"; do
            # Match AeroSpace window title (which starts with the active tab's title)
            if [[ -n "${brave_titles[$i]}" && "$window_title" == "${brave_titles[$i]}"* ]]; then
                assigned_ws="${brave_targets[$i]}"
                # Clear entry so duplicate active tab titles don't collide
                brave_titles[$i]=""
                break
            fi
        done
        aerospace move-node-to-workspace --window-id "$window_id" "$assigned_ws" --fail-if-noop

    elif [[ "$app_lower" == *"obsidian"* ]]; then
        aerospace move-node-to-workspace --window-id "$window_id" 1 --fail-if-noop

    else
        aerospace move-node-to-workspace --window-id "$window_id" 0 --fail-if-noop
    fi
done

