#!/usr/bin/env nu

let dir = $env.CURRENT_FILE | path dirname

def set [name: string, value: string] {
    tmux set -g $name $value
}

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

set @main_accent                  blue
set theme                         terminal
set window-status-current-format  $window_current
set pane-active-border            fg=black
set pane-border-style             fg=black
set status-style                  bg=default,fg=default
set status-position               bottom
set status-right-length           0
set status-left                   $status_left
set status-right                  $status_right
set status-justify                left
set window-status-current-style   default
set window-status-format          $window_format
set window-status-current-format  $window_current
set window-status-separator       " "
set automatic-rename-format       "#{b:pane_current_path}#{?@agent,,:#{pane_current_command}}"
