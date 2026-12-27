#!/usr/bin/env bash

# 统一主题配置变量（在 ~/.tmux.conf 中声明）：
#   @theme            主题名称：gruvbox | tokyonight | everforest | edge | sonokai | forest
#   @theme-background 主题模式：dark | light（默认 dark）
#   @theme-style      同模式下的细微风格变体（默认 default，具体可选值见各主题文件或 tmux/README.md）

theme_option="@theme"
default_theme="tokyonight"

background_option="@theme-background"
default_background="dark"

style_option="@theme-style"
default_style="default"

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

get_tmux_option() {
  local option_name="$1"
  local default_value="$2"

  local option_value
  option_value="$(tmux show-option -gqv "$option_name")"

  if [[ -z "$option_value" ]]; then
    echo "$default_value"
  else
    echo "$option_value"
  fi
}

tmux_set() {
  local option="$1"
  local value="$2"

  tmux set-option -gq "$option" "$value"
}

setw() {
  local option="$1"
  local value="$2"

  tmux set-window-option -gq "$option" "$value"
}

main() {
  local file

  THEME="$(get_tmux_option "$theme_option" "$default_theme")"
  THEME_BACKGROUND="$(get_tmux_option "$background_option" "$default_background")"
  THEME_STYLE="$(get_tmux_option "$style_option" "$default_style")"

  case "$THEME_BACKGROUND" in
    dark|light) ;;
    *) THEME_BACKGROUND="$default_background" ;;
  esac

  file="$CURRENT_DIR/theme/$THEME.tmux"

  if [[ -f "$file" ]]; then
    # 清除外部配置或插件残留的页签样式属性（如 underscore），避免影响 Powerline 渲染
    setw "window-status-style" "none"
    setw "window-status-current-style" "none"
    # shellcheck source=/dev/null
    source "$file"
  else
    echo "Error! Theme '$THEME' not found: $file" >&2
    exit 1
  fi
}

main
