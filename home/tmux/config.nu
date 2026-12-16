#!/usr/bin/env nu

def set --wrapped [...args] { tmux set ...$args }
def bind --wrapped [...args] { tmux bind -T ...$args }

set -g  default-command      nu
set -g  base-index           1
set -g  pane-base-index      1
set -g  status-keys          vi
set -g  mode-keys            vi
set -g  mouse                on
set -g  focus-events         on
set -g  escape-time          0
set -g  history-limit        9999
set -g  default-terminal     screen-256color
set -sa terminal-overrides   ",xterm*:Tc"

bind prefix          v   copy-mode
bind prefix          q   kill-pane
bind prefix          b   set-option status # toggle status line
bind prefix          '"' split-window -v -c "#{pane_current_path}"
bind prefix          %   split-window -h -c "#{pane_current_path}"

bind copy-mode-vi    v   send-keys -X begin-selection
bind copy-mode-vi    C-v send-keys -X rectangle-toggle
bind copy-mode-vi    y   send-keys -X copy-selection-and-cancel

for i in 1..9 {
    bind root $"M-($i)"   select-window -t $i
    bind root $"M-F($i)"  select-window -t $i
}
