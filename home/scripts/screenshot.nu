#!/usr/bin/env nu

# Dependencies:
# - astal-notifd
# - slurp: slurp
# - wayshot: wayshot
# - swappy: swappy
# - wl-clipbard: wl-copy

let SCREENSHOTS = $"($env.HOME)/Pictures/Screenshots"
let TARGET = $"($SCREENSHOTS)/(date now | format date %Y-%m-%d_%H-%M-%S).png"
let FM = $env.FILE_MANAGER | default "nautilus"

# Simple screenshot script that copies the result into
# clipboard and sends a notification with some actions
def main [
    --full (-f) # Fullscreen
] {
    mkdir $SCREENSHOTS

    if $full {
        wayshot $TARGET --silent
    } else {
        wayshot $TARGET -g (slurp) --silent
    }

    open $TARGET | wl-copy

    let res = (astal-notifd notify
        -n "Screenshot"
        -i "image-x-generic-symbolic"
        -I $TARGET
        -a "file=Show in Files"
        -a "view=View"
        -a "edit=Edit"
        "Screenshot Taken"
        $TARGET
    )

    match $res {
        "file" => (exec $FM $SCREENSHOTS),
        "view" => (xdg-open $TARGET),
        "edit" => (swappy -f $TARGET),
        _ => exit,
    }
}
