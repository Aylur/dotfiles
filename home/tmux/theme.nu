#!/usr/bin/env nu

let dir = $env.CURRENT_FILE | path dirname

def status [name: string, ...args: string] {
    printf "#(%s %s)" $"($dir)/status/($name).nu" ($args | str join " ")
}

def strjoin [sep: string, args: list<string>] {
    $args | str join $sep
}

let agent_color = "#{?#{==:#{@agent},working},yellow,#{?#{==:#{@agent},waiting},red,green}}"
let agent_icon = $"#{?@agent,#[fg=($agent_color)]󰚩 ,}"

let window_format = strjoin "" [
    "#[bold fg=default]#I"
    "#[fg=black]["
    $"#[nobold]($agent_icon)#[fg=default]#W"
    "#[bold fg=black]]"
]

let window_current = strjoin "" [
    "#[bold fg=#{@main_accent}]#I["
    $"#[nobold]($agent_icon)#[fg=default]#W"
    "#[bold fg=#{@main_accent}]]"
]

let status_left = strjoin "" [
    "#[fg=#{@main_accent}]"
    "#[noreverse]#{?client_prefix,,}"
    "#[reverse]#{?client_prefix,,}"
    "#[noreverse]#{?client_prefix, ,}"
    "#[fg=black][#[fg=default]#{session_name}#[fg=black]]"
    "#[fg=default] | "
]

let status_right = strjoin "  " (match (uname | get operating-system) {
    "Android" => [
        (status git "#{pane_current_path}")
        (status directory "#{pane_current_path}")
    ]
    _ => [
        (status git "#{pane_current_path}")
        (status directory "#{pane_current_path}")
        (status battery)
        $"#[bold](status time)"
    ]
})

tmux set -g @main_accent                 blue
tmux set -g theme                        terminal
tmux set -g window-status-current-format $window_current
tmux set -g pane-active-border           fg=black
tmux set -g pane-border-style            fg=black
tmux set -g status-style                 bg=default,fg=default
tmux set -g status-position              bottom
tmux set -g status-right-length          0
tmux set -g status-left                  $status_left
tmux set -g status-right                 $status_right
tmux set -g status-justify               left
tmux set -g window-status-current-style  default
tmux set -g window-status-format         $window_format
tmux set -g window-status-current-format $window_current
tmux set -g window-status-separator      " "
tmux set -g automatic-rename-format      "#{b:pane_current_path}#{?@agent,,:#{pane_current_command}}"
