#!/usr/bin/env bash

set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:${PATH:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_PATH="$SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}")"
SWITCH_SCRIPT="$SCRIPT_DIR/switch-theme.sh"
WATCHER_SRC="$SCRIPT_DIR/appearance-watcher.swift"

AGENT_LABEL="com.richard.auto-switch-theme"
PLIST_PATH="$HOME/Library/LaunchAgents/${AGENT_LABEL}.plist"
LOG_PATH="$HOME/Library/Logs/auto-switch-theme.log"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/auto-switch-theme"
WATCHER_BIN="$DATA_DIR/appearance-watcher"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}"
STATE_FILE="$STATE_DIR/auto-switch-theme.mode"
LOCK_DIR="${TMPDIR:-/tmp}/auto-switch-theme-${USER:-$(id -un)}.lock"

# 读取当前 macOS 系统外观模式（不依赖 System Events 权限）
get_appearance_mode() {
  local style
  style="$(/usr/bin/defaults read -g AppleInterfaceStyle 2>/dev/null || true)"
  if [[ "$style" == "Dark" ]]; then
    echo "dark"
  else
    echo "light"
  fi
}

# 防止 WatchPaths 短时间多次触发导致并发写配置文件
acquire_lock() {
  if mkdir "$LOCK_DIR" 2>/dev/null; then
    echo "$$" > "$LOCK_DIR/pid"
    trap 'rm -rf "$LOCK_DIR"' EXIT INT TERM
    return 0
  fi

  local old_pid=""
  if [[ -f "$LOCK_DIR/pid" ]]; then
    old_pid="$(cat "$LOCK_DIR/pid" 2>/dev/null || true)"
  fi

  if [[ -n "$old_pid" ]] && ! kill -0 "$old_pid" 2>/dev/null; then
    rm -rf "$LOCK_DIR"
    if mkdir "$LOCK_DIR" 2>/dev/null; then
      echo "$$" > "$LOCK_DIR/pid"
      trap 'rm -rf "$LOCK_DIR"' EXIT INT TERM
      return 0
    fi
  fi

  return 1
}

# 检查系统外观并在发生变化时同步主题
sync_theme() {
  local force="${1:-0}"

  if ! acquire_lock; then
    return 0
  fi

  local current_mode previous_mode=""
  current_mode="$(get_appearance_mode)"
  if [[ -f "$STATE_FILE" ]]; then
    previous_mode="$(cat "$STATE_FILE" 2>/dev/null || true)"
  fi

  if [[ "$force" != "1" && "$current_mode" == "$previous_mode" ]]; then
    return 0
  fi

  printf '[%s] 系统外观变化: %s -> %s\n' \
    "$(date '+%Y-%m-%d %H:%M:%S')" \
    "${previous_mode:-none}" \
    "$current_mode"

  "$SWITCH_SCRIPT" "$current_mode"

  mkdir -p "$STATE_DIR"
  printf '%s\n' "$current_mode" > "$STATE_FILE"
}

# 编译原生 Swift 外观监听器（监听 AppleInterfaceThemeChangedNotification）
build_watcher() {
  if [[ ! -f "$WATCHER_SRC" ]]; then
    echo "缺少监听器源码: $WATCHER_SRC" >&2
    return 1
  fi

  if ! command -v swiftc >/dev/null 2>&1; then
    echo "未找到 swiftc，请先安装 Xcode Command Line Tools: xcode-select --install" >&2
    return 1
  fi

  mkdir -p "$DATA_DIR"
  local tmp_bin="${WATCHER_BIN}.tmp.$$"
  swiftc -O "$WATCHER_SRC" -o "$tmp_bin"
  chmod +x "$tmp_bin"
  mv -f "$tmp_bin" "$WATCHER_BIN"
}

# 安装并启用 macOS LaunchAgent（基于原生 DistributedNotification 实时监听）
install_agent() {
  local uid_num
  uid_num="$(id -u)"

  chmod +x "$SCRIPT_PATH"
  mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"

  build_watcher

  cat > "$PLIST_PATH" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>${AGENT_LABEL}</string>
  <key>ProgramArguments</key>
  <array>
    <string>${WATCHER_BIN}</string>
    <string>${SCRIPT_PATH}</string>
    <string>run</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>ThrottleInterval</key>
  <integer>1</integer>
  <key>EnvironmentVariables</key>
  <dict>
    <key>PATH</key>
    <string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
  </dict>
  <key>StandardOutPath</key>
  <string>${LOG_PATH}</string>
  <key>StandardErrorPath</key>
  <string>${LOG_PATH}</string>
</dict>
</plist>
EOF

  /usr/bin/plutil -lint "$PLIST_PATH" >/dev/null

  /bin/launchctl bootout "gui/${uid_num}/${AGENT_LABEL}" 2>/dev/null || true
  /bin/launchctl bootstrap "gui/${uid_num}" "$PLIST_PATH"

  echo "已安装并启用 LaunchAgent: $PLIST_PATH"
  echo "监听器二进制: $WATCHER_BIN"
  echo "日志文件: $LOG_PATH"
}

# 卸载 LaunchAgent
uninstall_agent() {
  local uid_num
  uid_num="$(id -u)"

  /bin/launchctl bootout "gui/${uid_num}/${AGENT_LABEL}" 2>/dev/null || true
  rm -f "$PLIST_PATH" "$WATCHER_BIN"
  rmdir "$DATA_DIR" 2>/dev/null || true

  echo "已卸载 LaunchAgent: $AGENT_LABEL"
}

# 查看当前状态与日志
status_agent() {
  local uid_num current_mode cached_mode="none" watcher_pid=""
  uid_num="$(id -u)"
  current_mode="$(get_appearance_mode)"
  if [[ -f "$STATE_FILE" ]]; then
    cached_mode="$(cat "$STATE_FILE" 2>/dev/null || echo 'none')"
  fi
  watcher_pid="$(pgrep -f "^${WATCHER_BIN}( |$)" 2>/dev/null | head -n 1 || true)"

  echo "当前系统外观: $current_mode"
  echo "上次同步状态: $cached_mode ($STATE_FILE)"
  echo "LaunchAgent 文件: $PLIST_PATH"
  echo "监听器二进制: $WATCHER_BIN"

  if /bin/launchctl print "gui/${uid_num}/${AGENT_LABEL}" >/dev/null 2>&1; then
    echo "LaunchAgent 状态: 已加载${watcher_pid:+ (PID: $watcher_pid)}"
  else
    echo "LaunchAgent 状态: 未加载"
  fi

  if [[ -f "$LOG_PATH" ]]; then
    echo "--- 最近日志 ($LOG_PATH) ---"
    tail -n 10 "$LOG_PATH"
  fi
}

usage() {
  cat <<EOF
用法: $(basename "$0") [命令]

命令:
  run         检查当前系统外观，仅在变化时切换主题（默认，供 launchd 调用）
  --force     忽略缓存状态，强制按当前系统外观同步一次主题
  install     编译监听器并安装 LaunchAgent（登录自启 + 实时监听系统外观变化）
  uninstall   卸载并移除 LaunchAgent
  status      查看 LaunchAgent 状态、当前外观与最近日志
  -h, --help  显示帮助信息
EOF
}

case "${1:-run}" in
  run)
    sync_theme 0
    ;;
  --force|force)
    sync_theme 1
    ;;
  install)
    install_agent
    ;;
  uninstall)
    uninstall_agent
    ;;
  status)
    status_agent
    ;;
  -h|--help)
    usage
    ;;
  *)
    echo "未知参数: $1" >&2
    usage >&2
    exit 1
    ;;
esac
