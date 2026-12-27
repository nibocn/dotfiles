# Scripts 使用说明

## 系统明暗主题自动切换

由 `auto_switch_theme.sh` 与 `switch-theme.sh` 配合完成：

- **触发机制**：通过 macOS 原生 `launchd` LaunchAgent（`WatchPaths` 监听 `~/Library/Preferences/.GlobalPreferences.plist` + `RunAtLoad`）实现零常驻进程的事件驱动触发。
- **状态比对**：使用 `defaults read -g AppleInterfaceStyle` 检测系统外观，并与缓存状态文件比对，仅在明暗状态真正变化时调用 `switch-theme.sh`。
- **联动范围**：Kitty、Zsh（`NVIM_BG`）、Neovim（所有活跃 socket）、Tmux 以及 macOS Terminal.app。

### 启用步骤

```bash
# 1. 如果之前有手动 nohup 启动的旧进程，先停掉
pkill -f auto_switch_theme.sh

# 2. 安装并启用开机自启 LaunchAgent（以后无需再手动执行）
~/.local/dotfiles/scripts/auto_switch_theme.sh install

# 3. 查看状态与日志
~/.local/dotfiles/scripts/auto_switch_theme.sh status
```

### 常用命令

```bash
# 忽略缓存状态，强制按当前系统外观同步一次主题
~/.local/dotfiles/scripts/auto_switch_theme.sh --force

# 手动切换到指定主题
~/.local/dotfiles/scripts/switch-theme.sh dark
~/.local/dotfiles/scripts/switch-theme.sh light

# 卸载开机自启 LaunchAgent
~/.local/dotfiles/scripts/auto_switch_theme.sh uninstall

# 查看帮助
~/.local/dotfiles/scripts/auto_switch_theme.sh --help
```

### 相关路径与说明

| 用途 | 路径 |
| :--- | :--- |
| LaunchAgent 配置 | `~/Library/LaunchAgents/com.richard.auto-switch-theme.plist` |
| 运行日志 | `~/Library/Logs/auto-switch-theme.log` |
| 状态缓存文件 | `~/.local/state/auto-switch-theme.mode` |

- 安装后在「系统设置 → 通用 → 登录项与扩展 → Background App Activity」中会显示为 `auto_switch_theme.sh`。
- 如需更新 plist 配置，重新执行 `~/.local/dotfiles/scripts/auto_switch_theme.sh install` 即可自动覆盖并重新加载。
