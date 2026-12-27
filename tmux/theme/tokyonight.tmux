#!/usr/bin/env bash
# TokyoNight theme for Tmux
#   @theme-background: dark | light
#   @theme-style:
#     dark  -> default (同 storm) | storm | night | moon
#     light -> default (同 day) | day

resolve_colors() {
  local background="${THEME_BACKGROUND:-dark}"
  local style="${THEME_STYLE:-default}"

  case "$background" in
    light)
      case "$style" in
        day|default|*)
          bg_color="#e9e9ec"
          fg_color="#4f97f5"
          bg2_color="#a8aecb"
          fg2_color="#5981b5"
          ;;
      esac
      ;;
    dark|*)
      bg2_color="#3b4261"
      fg2_color="#3b4261"
      case "$style" in
        night)
          bg_color="#16161e"
          fg_color="#7aa2f7"
          ;;
        moon)
          bg_color="#1e2030"
          fg_color="#82aaff"
          ;;
        storm|default|*)
          bg_color="#1f2335"
          fg_color="#7aa2f7"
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

#+------------+
#+ Clock Mode +
#+------------+
setw "clock-mode-colour" "cyan"

# bell
setw "window-status-bell-style" "bg=$bg_color,fg=cyan"

#+----------+
#+ Messages +
#+---------+
tmux_set "message-style" "bg=$bg2_color,fg=$fg_color"
tmux_set "message-command-style" "bg=$bg2_color,fg=$fg_color"

#+-------+
#+ Panes +
#+-------+
tmux_set "pane-border-style" "fg=$fg2_color"
tmux_set "pane-active-border-style" "fg=$fg_color"

#+--- Bars ---+
tmux_set "status-left" "#{?client_prefix,#[fg=$bg_color]#[bg=magenta] #S #[fg=magenta]#[bg=$bg_color],#[fg=$bg_color]#[bg=$fg_color]#[bold] #S #[fg=$fg_color]#[bg=$bg_color]}"

tmux_set "status-right" "#{?pane_in_mode,#[fg=cyan]#[bg=$bg_color]#[fg=$bg_color]#[bg=cyan] Copy #[fg=$bg_color]#[bg=cyan],}#[fg=$bg2_color,bg=$bg_color]#[fg=$fg_color,bg=$bg2_color] %a %m-%d %H:%M "

#+--- Windows ---+
tmux_set "window-status-format" "#[fg=$bg_color,bg=$bg2_color] #[fg=LightSlateGray,bg=$bg2_color]#I #[fg=LightSlateGray,bg=$bg2_color] #[fg=LightSlateGray,bg=$bg2_color]#W #F #[fg=$bg2_color,bg=$bg_color]"

tmux_set "window-status-current-format" "#[fg=$bg_color,bg=$bg2_color]#[fg=$fg_color,bg=$bg2_color,bold] #I  #W #F #[fg=$bg2_color,bg=$bg_color]"

tmux_set "window-status-separator" ""
