#!/usr/bin/env bash
# Sonokai theme for Tmux
#   @theme-background: dark（仅暗色，light 自动回退到 dark）
#   @theme-style:      default (同 atlantis) | atlantis | shusia | andromeda | maia

resolve_colors() {
  local background="${THEME_BACKGROUND:-dark}"
  local style="${THEME_STYLE:-default}"

  case "$background" in
    dark|light|*)
      case "$style" in
        shusia)
          bg_color="#343136"
          fg_color="#49464e"
          ;;
        andromeda)
          bg_color="#2f323e"
          fg_color="#404555"
          ;;
        maia)
          bg_color="#2e383e"
          fg_color="#424b53"
          ;;
        atlantis|default|*)
          bg_color="#303541"
          fg_color="#434c5b"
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
tmux_set "status-style" "bg=$bg_color, fg=$fg_color"

#+-------+
#+ Panes +
#+-------+
tmux_set "pane-border-style" "fg=$fg_color"
tmux_set "pane-active-border-style" "fg=blue"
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
tmux_set "status-left" "#{?client_prefix,#[fg=black]#[bg=magenta] #S #[fg=magenta]#[bg=$bg_color],#[fg=black]#[bg=green] #S #[fg=green]#[bg=$bg_color]}"

tmux_set "status-right" "#{?pane_in_mode,#[fg=blue]#[bg=$bg_color]#[fg=black]#[bg=blue] Copy #[fg=$bg_color]#[bg=blue],}#[fg=$fg_color,bg=$bg_color]#[fg=white,bg=$fg_color] %a %m-%d %H:%M "

#+--- Windows ---+
tmux_set "window-status-format" "#[fg=$bg_color,bg=$fg_color] #[fg=white,bg=$fg_color]#I #[fg=white,bg=$fg_color] #[fg=white,bg=$fg_color]#W #F #[fg=$fg_color,bg=$bg_color]"

tmux_set "window-status-current-format" "#[fg=$bg_color,bg=cyan] #[fg=black,bg=cyan]#I #[fg=black,bg=cyan] #[fg=black,bg=cyan]#W #F #[fg=cyan,bg=$bg_color]"

tmux_set "window-status-separator" ""
