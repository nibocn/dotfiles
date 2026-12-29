# Scripts 使用说明

## 系统明暗主题自动切换

由 `appearance-watcher.swift`、`auto_switch_theme.sh` 与 `switch-theme.sh` 配合完成：

- **触发机制**：在 `install` 时使用系统自带 `swiftc` 编译极简原生监听器（订阅 `AppleInterfaceThemeChangedNotification` 分布式通知），并由 macOS `launchd` LaunchAgent（`RunAtLoad` + `KeepAlive`）托管，系统切换外观时毫秒级触发（避免 `WatchPaths` 等待 `cfprefsd` 延迟落盘）。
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
| 监听器二进制 | `~/.local/share/auto-switch-theme/appearance-watcher` |
| 运行日志 | `~/Library/Logs/auto-switch-theme.log` |
| 状态缓存文件 | `~/.local/state/auto-switch-theme.mode` |

- 安装后在「系统设置 → 通用 → 登录项与扩展 → Background App Activity」中会显示为 `appearance-watcher`。
- 如需更新监听器或 plist 配置，重新执行 `~/.local/dotfiles/scripts/auto_switch_theme.sh install` 即可自动重新编译、覆盖并重新加载。

## LG 显示器输入源与音频切换

由 `lg-switch.sh` 与 `lg-display-toggle.py` 配合完成（不依赖 BetterDisplay Pro）：

- **DDC 输入源切换**：使用 `m1ddc`（`brew install m1ddc`）调用 LG 的 `input-alt`（`208`=DP1、`144`=HDMI1、`145`=HDMI2）。
- **软断开 / 重连**：使用 `lg-display-toggle.py` 调用 macOS `CoreGraphics` 私有 API `CGSConfigureDisplayEnabled`（默认会话级 `kCGConfigureForSession`，并将最近一次 `displayID` 缓存到 `~/.lg-display-id` 以便断连后恢复，且阻止断开最后一个活跃显示器）。
- **音频输出切换**：使用 `SwitchAudioSource`（`brew install switchaudio-osx`）。

### 常用命令

```bash
# 按模式切换（mac / ps4 / switch / next）
~/.local/dotfiles/scripts/lg-switch.sh switch
~/.local/dotfiles/scripts/lg-switch.sh mac

# 查看当前保存的模式与显示器软连接状态
~/.local/dotfiles/scripts/lg-switch.sh status

# 单独查看或控制显示器软断开
/usr/bin/python3 ~/.local/dotfiles/scripts/lg-display-toggle.py list
/usr/bin/python3 ~/.local/dotfiles/scripts/lg-display-toggle.py status
/usr/bin/python3 ~/.local/dotfiles/scripts/lg-display-toggle.py off
/usr/bin/python3 ~/.local/dotfiles/scripts/lg-display-toggle.py on
```
