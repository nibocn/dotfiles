# AGENTS.md

本文件为后续在本仓库中协作的 AI Agent 提供项目结构、核心联动机制、修改约束与校验规范。

## 1. 项目概览

- **仓库定位**：个人 macOS 开发环境 dotfiles 配置库，默认存放路径为 `~/.local/dotfiles`（当前主分支为 `master`）。
- **目标平台**：macOS（以 Apple Silicon `/opt/homebrew` 为主，兼顾 Intel `/usr/local`）。
- **核心技术栈与工具链**：
  - **Shell**：Zsh + Zinit（Turbo 延迟加载）+ Powerlevel10k + fzf + eza + fd + ripgrep + bat + z.lua
  - **终端与复用**：Kitty、macOS Terminal.app（主力）；Tmux（主力，前缀键为 `Ctrl-g`）；iTerm2 / WezTerm / Alacritty / Zellij（备用或历史配置）
  - **窗口管理**：AeroSpace（当前主力平铺窗口管理器）；Yabai + skhd（历史配置）
  - **编辑器**：Neovim（`$EDITOR=nvim`，主配置位于仓库外；仓库内 `vim/` 为传统 VimL 配置）、IdeaVim（`ideavimrc`）、VSCodeVim（`vscode/vscodevimrc`）、Sublime Text（历史配置）
  - **输入法与键位**：Rime / Squirrel 鼠须管五笔 86（`rime/`）、Karabiner-Elements（`mac_karabiner/`）
  - **硬件与自动化脚本**：`scripts/` 下的系统明暗主题自动切换、LG 显示器 DDC 输入源与音频切换等脚本

## 2. 目录结构与模块状态

> 修改配置前，请先区分**活跃主力模块**与**历史/备用模块**，避免误改已停用配置。

### 根目录核心文件

| 路径 | 状态 | 说明 |
| :--- | :--- | :--- |
| `zshrc` | 活跃 | Zsh 主配置（Homebrew、Zinit 插件、P10k、FZF、别名、代理函数、历史记录） |
| `.gitconfig` | 活跃 | Git 全局配置（别名、LFS、Beyond Compare 3、GPG 签名、GCM、工作目录 `includeIf`） |
| `brew.sh` | 活跃 | Homebrew CLI 与 Cask 软件包安装/升级脚本（交互式） |
| `ideavimrc` | 活跃 | JetBrains IDE 的 IdeaVim 配置（Leader 为空格） |
| `bat.conf` | 活跃 | `bat` 主题与自定义语法映射 |
| `pip.conf` | 活跃 | Python pip 镜像源（阿里云）与列表格式配置 |
| `.editorconfig` | 活跃 | 通用代码缩进与换行规范 |
| `softlink.sh` | 历史/部分 | 仅覆盖部分早期配置的软链接（**非全量部署脚本**，见第 4 节） |

### 子目录模块

| 目录 | 状态 | 说明 |
| :--- | :--- | :--- |
| `aerospace/` | 活跃 | `aerospace.toml`（`config-version = 2`），多显示器 workspace 强制分配与窗口浮动规则 |
| `kitty/` | 活跃 | `kitty.conf`，主力终端配置（字体 `Maple Mono NL NR NF CN`、无边框、`macos_option_as_alt`） |
| `terminal/gruvbox-theme/` | 活跃 | macOS 原生 Terminal.app 的 `Gruvbox-Dark.terminal` / `Gruvbox-Light.terminal` 描述文件与色板 |
| `tmux/` | 活跃 | `tmux.conf`、`theme.tmux` 及 `theme/*.tmux`（`gruvbox`、`tokyonight`、`edge`、`everforest`、`forest`、`sonokai`） |
| `rime/` | 活跃 | 鼠须管（Squirrel）与五笔 86 配置；按应用启用 `ascii_mode` 与 `vim_mode` |
| `scripts/` | 活跃 | 系统主题联动脚本（`switch-theme.sh`、`auto_switch_theme.sh`）、显示器切换（`lg-switch.sh`）等 |
| `vscode/` | 活跃 | `vscodevimrc` |
| `fzf/` | 活跃 | `preview.sh`，供 `FZF_DEFAULT_OPTS` 调用的文件预览脚本（优先 `bat`） |
| `dircolors/` | 活跃 | `ls` / `dircolors` 配色文件 |
| `terminfo/` | 活跃 | `tmux-256color-italic` 与 `xterm-256color-italic` 终端能力定义 |
| `mac_karabiner/` | 按需 | Karabiner 复杂改键 JSON，目标目录为 `~/.config/karabiner/assets/complex_modifications` |
| `ranger/` | 按需 | `rc.conf` 文件管理器配置 |
| `vim/` | 历史/备用 | 传统 VimL 配置（`init.vim`、`plugins.vim` 等），本地差异文件 `_machine_specific.vim` 已被 gitignore |
| `yabai/` | 历史 | 旧版 `yabairc` / `skhdrc` 及多份备份（已被 `aerospace/` 替代） |
| `iterm2/`、`alacritty/`、`wezterm/` | 历史/备用 | 其他终端模拟器的主题与配置 |
| `zellij/`、`sublime/`、`zsh/custom/` | 历史/备用 | Zellij 配置、Sublime 配置及 Oh-My-Zsh 示例模板 |

## 3. 核心跨模块联动机制（修改前必读）

### 3.1 系统明暗主题自动切换链路

1. `scripts/auto_switch_theme.sh` + `scripts/appearance-watcher.swift`：在 `install` 时编译极简 Swift 原生监听器到 `~/.local/share/auto-switch-theme/appearance-watcher`，通过 macOS `launchd` LaunchAgent（`RunAtLoad` + `KeepAlive`）托管并订阅 `AppleInterfaceThemeChangedNotification` 分布式通知，在系统外观变化瞬间触发 `auto_switch_theme.sh run`（使用 `defaults read -g AppleInterfaceStyle` 比对缓存状态 `~/.local/state/auto-switch-theme.mode`，仅在外观真正变化时调用同目录的 `scripts/switch-theme.sh dark|light`）；支持 `install` / `uninstall` / `status` / `--force` 子命令管理服务。
2. `scripts/switch-theme.sh`：使用 macOS BSD `sed -i ''` 原地切换注释并重载多个工具，**强依赖以下约定**：
   - **Kitty**：匹配 `~/.config/kitty/kitty.conf` 中的 `include ~/.config/kitty/kitty-themes/themes/gruvbox-{dark,light}.conf`，并向 `kitty` 进程发送 `SIGUSR1` 重载。
   - **Zsh & Neovim**：切换 `~/.zshrc` 中的 `export NVIM_BG={dark,light}`、写入 `/tmp/nvim_variant`，并遍历 `${TMPDIR:-/tmp}/nvim.richard` 下的 `nvim.*.0` socket 发送 `--remote-send "<Esc>:set background=..."`。
   - **Tmux**：切换 `~/.tmux.conf` 中的 `set -g @theme-background "{dark,light}"`，并执行 `tmux source-file ~/.tmux.conf`（由 `tmux/theme.tmux` 按 `@theme` 加载对应主题脚本）。
   - **Terminal.app**：通过 AppleScript（运行中）或 `defaults write`（未运行时）切换名为 `Gruvbox-Dark` / `Gruvbox-Light` 的 Profile。

**约束**：修改上述任何主题配置行、Profile 名称或 `switch-theme.sh` 正则时，必须成对核对 `light` 与 `dark` 分支，确保不会破坏自动切换。

### 3.2 输入法与 Vim 模式联动

- 当前方案基于 Rime / Squirrel 自身的 `app_options`（`rime/squirrel.custom.yaml`）为 `kitty`、JetBrains IDE、`Terminal.app`、`iTerm2` 启用 `ascii_mode: true` 与 `vim_mode: true`。
- 旧版基于 `im-select` 的自动切换方案已从 `ideavimrc` 中注释移除，不要无故恢复或混用两套方案。

### 3.3 多显示器与硬件脚本依赖

- `aerospace/aerospace.toml` 强依赖外接显示器名称（`Built-in Retina Display`、`LG ULTRAGEAR`、`RTK UHD HDR`、`U2790B`、`LG HDR 4K`）进行 workspace `1-5` / `6-9` 分配。
- `scripts/lg-switch.sh` 依赖 `m1ddc`（`brew install m1ddc`）、`SwitchAudioSource`（`brew install switchaudio-osx`）与同目录的 `scripts/lg-display-toggle.py`（通过 `CoreGraphics` 私有 API `CGSConfigureDisplayEnabled` 软断开/重连显示器），通过状态文件 `~/.lg-display-mode` 与 `~/.lg-display-id` 在 `mac`（DP1）/ `ps4`（HDMI1）/ `switch`（HDMI2）之间切换显示输入源、软连接状态与音频输出。

## 4. 部署方式与安全边界

- **`softlink.sh` 不是全量安装脚本**：它仅建立早期部分配置（`dircolors`、`.gitconfig`、`pip.conf`、`vim` snippets/coc、`ranger`、`yabai`、`alacritty`）的软链接，并未覆盖 `zshrc`、`aerospace`、`kitty`、`tmux`、`rime`、`ideavimrc`、`terminal` 等模块。切勿假设执行 `softlink.sh` 即可部署全部改动。
- **禁止擅自触碰宿主机运行态**：除非用户明确要求，不要直接执行 `brew.sh`、`softlink.sh`、`scripts/switch-theme.sh`、`scripts/auto_switch_theme.sh` 或 `scripts/lg-switch.sh`，也不要修改仓库外的 `~/.zshrc`、`~/.tmux.conf`、`defaults` 等真实环境状态。
- **敏感信息与本地文件边界**：
  - 严禁向仓库提交任何密码、Token、API Key、SSH 私钥、代理节点订阅或个人敏感日志。
  - 保留 `.gitconfig` 中的 `[includeIf "gitdir:~/Work/hand/"]`、`commit.gpgSign = true` 与 `git-credential-manager` 配置，未经用户要求不要移除或覆写。
  - `.gitignore` 已忽略 `.DS_Store`、`*.swp`、`*.log`、`_machine_specific.vim`、`nohup.out`；工作区中若出现 `nohup.out` 等运行产物，不要将其加入暂存区，也不要随意删除可能仍在写入的后台日志。

## 5. 编码规范与风格约定

- **缩进与换行**（以 `.editorconfig` 为准）：UTF-8、LF、2 空格缩进、去除行尾空格、文件末尾保留换行；`*.snippets` 使用 Tab（宽度 4）。
- **Vim Fold Markers**：`zshrc`、`tmux/tmux.conf`、`ideavimrc`、`bat.conf`、`kitty/kitty.conf`、`vim/*.vim` 等文件使用 `# vim: set fdl=0 fdm=marker:` 及 `{{{` / `}}}` 折叠标记，新增或调整区块时保持标记成对。
- **macOS 兼容性**：
  - Shell 脚本需兼容 macOS 自带 BSD 工具（例如原地替换必须使用 `sed -i ''`，而非 GNU `sed -i`）。
  - 涉及 Homebrew 路径时优先同时兼容 `/opt/homebrew` 与 `/usr/local`。
- **字体一致性**：主力终端与输入法当前统一使用 `Maple Mono NL NR NF CN`。

## 6. 修改后的校验建议

本仓库无统一单元测试套件，修改配置或脚本后应按文件类型执行无副作用的静态语法校验：

```bash
# Shell 脚本语法检查
bash -n scripts/<script>.sh
zsh -n zshrc

# TOML 校验（如 aerospace/aerospace.toml）
python3 -c "import tomllib; tomllib.load(open('aerospace/aerospace.toml', 'rb'))"

# JSON 校验（如 mac_karabiner/*.json、vim/coc-settings.json）
python3 -m json.tool <file.json> > /dev/null

# Lua 语法检查（如 wezterm/wezterm.lua，需本机安装 luac）
luac -p wezterm/wezterm.lua
```

## 7. Git 提交规范

参考仓库历史提交风格，使用 Conventional Commits + 简体中文描述为主：

- 常用前缀：`feat(<scope>): ...`、`config(<scope>): ...`、`fix(<scope>): ...`、`docs(<scope>): ...`
- 示例：`feat(terminal): 增加主题配置和系统自动切换逻辑`、`config(aerospace): 适配便携显示器`
- 注意：`.gitconfig` 开启了 `commit.gpgSign = true`，在无交互/沙盒环境中执行 `git commit` 可能因 GPG 签名提示而失败；除非用户明确要求，不要自动执行 `git commit` 或 `git push`。
