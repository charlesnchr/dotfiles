#!/bin/bash
# Create missing priority windows and sort

# Window IDs survive renaming and renumbering.
current_window_id=$(tmux display-message -p "#{window_id}")

# Check for ranger window
if ! tmux list-windows -F "#{window_name}" | grep -qi "ranger"; then
    tmux new-window -n ranger 'zsh -i -c "ranger"'
fi

# Check for nvim window
if ! tmux list-windows -F "#{window_name}" | grep -qi "nvim"; then
    tmux new-window -n nvim
    tmux send-keys -t nvim 'penv && nvim' Enter
fi

# Check for claude window
if ! tmux list-windows -F "#{window_name}" | grep -qi "claude"; then
    tmux new-window -n claude
    tmux send-keys -t claude 'ccv -y' Enter
fi

# Check for log window
if ! tmux list-windows -F "#{window_name}" | grep -qi "log"; then
    tmux new-window -n log
fi

# If there's no zsh window, create one. If there are unnamed windows, rename the first one to zsh
if ! tmux list-windows -F "#{window_name}" | grep -q "^zsh$"; then
    # Look for the first window that might be a shell (common default names)
    first_shell=$(tmux list-windows -F "#{window_index}:#{window_name}" | grep -E ":(zsh|bash|sh|fish|.*shell.*|^[0-9]+)$" | head -1 | cut -d: -f1)
    if [[ -n "$first_shell" ]]; then
        tmux rename-window -t "$first_shell" zsh
    else
        tmux new-window -n zsh
    fi
fi

~/bin/tmux-sort-windows.sh "$current_window_id"
