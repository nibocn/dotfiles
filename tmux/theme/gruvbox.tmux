#!/usr/bin/env bash
# Gruvbox Material theme for Tmux
#   @theme-background: dark | light
#   @theme-style:
#     dark  -> default (默认) | soft | hard
#     light -> default (默认) | soft | hard

resolve_colors() {
  local background="${THEME_BACKGROUND:-dark}"
  local style="${THEME_STYLE:-default}"

  case "$background" in
    light)
      case "$style" in
        soft)
          bg_color="#ebdbb4"
          fg_color="#dac9a7"
          ;;
        hard)
          bg_color="#f3eac9"
          fg_color="#eee0b9"
          ;;
        default|*)
          bg_color="#f2e5be"
          fg_color="#e5d5af"
          ;;
      esac
      ;;
    dark|*)
      case "$style" in
        soft)
          bg_color="#3c3836"
          fg_color="#665c55"
          ;;
        hard)
          bg_color="#282828"
          fg_color="#504945"
          ;;
        default|*)
          bg_color="#32302f"
          fg_color="#5a524d"
          ;;
      esac
      ;;
  esac
}

resolve_colors

#+---------+
#+ Options +
#+---------+
tmux_set "status" "on"

#+--------+
#+ Status +
#+--------+
#+--- Layout ---+
tmux_set "status-justify" "left"

#+--- Colors ---+
tmux_set "status-style" "bg=$bg_color,fg=$fg_color"

#+-------+
#+ Panes +
#+-------+
tmux_set "pane-border-style" "fg=$fg_color"
tmux_set "pane-active-border-style" "fg=cyan"
tmux_set "display-panes-colour" "blue"
tmux_set "display-panes-active-colour" "brightblack"

#+------------+
#+ Clock Mode +
#+------------+
setw "clock-mode-colour" "cyan"

# bell
setw "window-status-bell-style" "bg=$bg_color,fg=cyan"

#+----------+
#+ Messages +
#+---------+
tmux_set "message-style" "bg=$bg_color,fg=cyan"
tmux_set "message-command-style" "bg=$bg_color,fg=cyan"

#+--------+
#+ Status +
#+--------+
#+--- Bars ---+
tmux_set "status-left" "#{?client_prefix,#[fg=black]#[bg=green] #S #[fg=green]#[bg=$bg_color],#[fg=black]#[bg=blue] #S #[fg=blue]#[bg=$bg_color]}"

tmux_set "status-right" "#{?pane_in_mode,#[fg=cyan]#[bg=$bg_color]#[fg=black]#[bg=cyan] Copy #[fg=$bg_color]#[bg=cyan],}#[fg=$fg_color,bg=$bg_color]#[fg=white,bg=$fg_color] %a %m-%d %H:%M "

#+--- Windows ---+
tmux_set "window-status-format" "#[fg=$bg_color,bg=$fg_color] #[fg=white,bg=$fg_color]#I #[fg=white,bg=$fg_color] #[fg=white,bg=$fg_color]#W #F #[fg=$fg_color,bg=$bg_color]"

tmux_set "window-status-current-format" "#[fg=$bg_color,bg=yellow] #[fg=black,bg=yellow]#I #[fg=black,bg=yellow] #[fg=black,bg=yellow]#W #F #[fg=yellow,bg=$bg_color]"

tmux_set "window-status-separator" ""
