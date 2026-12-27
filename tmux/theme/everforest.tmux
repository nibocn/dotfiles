#!/usr/bin/env bash
# Everforest theme for Tmux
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
          bg_color="#eeead6"
          fg_color="#e0ddcb"
          ;;
        hard)
          bg_color="#f7f4e2"
          fg_color="#e9e7d4"
          ;;
        default|*)
          bg_color="#f2efdc"
          fg_color="#e4e1cd"
          ;;
      esac
      ;;
    dark|*)
      case "$style" in
        soft)
          bg_color="#3c474d"
          fg_color="#505a60"
          ;;
        hard)
          bg_color="#323c41"
          fg_color="#445055"
          ;;
        default|*)
          bg_color="#374247"
          fg_color="#4a555b"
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
tmux_set "display-panes-colour" "green"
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
tmux_set "status-left" "#{?client_prefix,#[fg=black]#[bg=magenta] #S #[fg=magenta]#[bg=$bg_color],#[fg=black]#[bg=green] #S #[fg=green]#[bg=$bg_color]}"

tmux_set "status-right" "#{?pane_in_mode,#[fg=cyan]#[bg=$bg_color]#[fg=black]#[bg=cyan] Copy #[fg=$bg_color]#[bg=cyan],}#[fg=$fg_color,bg=$bg_color]#[fg=LightSlateGray,bg=$fg_color] %a %m-%d %H:%M "

#+--- Windows ---+
tmux_set "window-status-format" "#[fg=$bg_color,bg=$fg_color] #[fg=LightSlateGray,bg=$fg_color]#I #[fg=LightSlateGray,bg=$fg_color] #[fg=LightSlateGray,bg=$fg_color]#W #F #[fg=$fg_color,bg=$bg_color]"

tmux_set "window-status-current-format" "#[fg=$bg_color,bg=DarkGray] #[fg=black,bg=DarkGray]#I #[fg=black,bg=DarkGray] #[fg=black,bg=DarkGray]#W #F #[fg=DarkGray,bg=$bg_color]"

tmux_set "window-status-separator" ""
