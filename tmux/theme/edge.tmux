#!/usr/bin/env bash
# Edge theme for Tmux
#   @theme-background: dark | light
#   @theme-style:
#     dark  -> default (默认) | aura | neon
#     light -> default (默认)

resolve_colors() {
  local background="${THEME_BACKGROUND:-dark}"
  local style="${THEME_STYLE:-default}"

  case "$background" in
    light)
      font_fg_color="black"
      case "$style" in
        default|*)
          bg_color="#eef1f4"
          fg_color="#dde2e7"
          ;;
      esac
      ;;
    dark|*)
      font_fg_color="white"
      case "$style" in
        aura)
          bg_color="#2f323e"
          fg_color="#404555"
          ;;
        neon)
          bg_color="#2f3242"
          fg_color="#3f455a"
          ;;
        default|*)
          bg_color="#30323a"
          fg_color="#414550"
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
# tmux_set "status-right-length" "100"

#+--------+
#+ Status +
#+--------+
#+--- Layout ---+
tmux_set "status-justify" "left"

#+--- Colors ---+
tmux_set "status-style" "bg=$bg_color, fg=$fg_color"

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
tmux_set "status-left" "#{?client_prefix,#[fg=$bg_color]#[bg=magenta] #S #[fg=magenta]#[bg=$bg_color],#[fg=$bg_color]#[bg=green] #S #[fg=green]#[bg=$bg_color]}"

tmux_set "status-right" "#{?pane_in_mode,#[fg=cyan]#[bg=$bg_color]#[fg=$bg_color]#[bg=cyan] Copy #[fg=$bg_color]#[bg=cyan],}#[fg=$fg_color,bg=$bg_color]#[fg=$font_fg_color,bg=$fg_color] %a %m-%d %H:%M "

#+--- Windows ---+
tmux_set "window-status-format" "#[fg=$bg_color,bg=$fg_color] #[fg=$font_fg_color,bg=$fg_color]#I #[fg=$font_fg_color,bg=$fg_color] #[fg=$font_fg_color,bg=$fg_color]#W #F #[fg=$fg_color,bg=$bg_color]"

tmux_set "window-status-current-format" "#[fg=$bg_color,bg=brightblue] #[fg=$bg_color,bg=brightblue]#I #[fg=$bg_color,bg=brightblue] #[fg=$bg_color,bg=brightblue]#W #F #[fg=brightblue,bg=$bg_color]"

tmux_set "window-status-separator" ""
