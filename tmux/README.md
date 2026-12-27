# Tmux

## 主题

所有主题统一通过 `~/.tmux.conf` 中的 **3 个变量** 进行切换：

| 变量 | 说明 | 可选值 / 默认值 |
| :--- | :--- | :--- |
| `@theme` | 主题名称 | `gruvbox` / `tokyonight` / `everforest` / `edge` / `sonokai` / `forest`（默认 `tokyonight`） |
| `@theme-background` | 明暗模式 | `dark` / `light`（默认 `dark`，异常值自动回退到 `dark`） |
| `@theme-style` | 同模式下的细微风格变体 | 默认 `default`；未指定或与当前主题/模式不匹配时，自动回退到该模式下的默认风格 |

### 各主题支持的模式与风格

| `@theme` | `dark` 支持的 `@theme-style` | `light` 支持的 `@theme-style` | 备注 |
| :--- | :--- | :--- | :--- |
| `gruvbox` | `default`（默认）、`soft`、`hard` | `default`（默认）、`soft`、`hard` | 完整支持明暗切换 |
| `everforest` | `default`（默认）、`soft`、`hard` | `default`（默认）、`soft`、`hard` | 完整支持明暗切换 |
| `tokyonight` | `default`（同 `storm`）、`storm`、`night`、`moon` | `default`（同 `day`）、`day` | 切到 `light` 时自动使用 `day` 配色 |
| `edge` | `default`（默认）、`aura`、`neon` | `default`（默认） | 切到 `light` 时自动回退到 `default` |
| `sonokai` | `default`（同 `atlantis`）、`atlantis`、`shusia`、`andromeda`、`maia` | 暂仅暗色（自动回退到 `dark`） | 仅暗色主题 |
| `forest` | `default`（默认） | 暂仅暗色（自动回退到 `dark`） | 单一暗色配置 |

### 配置示例

在 `~/.tmux.conf` 中声明变量并引入 `tmux.conf`：

```conf
# 1. 选择主题名称
set -g @theme "gruvbox"

# 2. 选择明暗模式（配合 scripts/switch-theme.sh 自动切换）
set -g @theme-background "dark"
# set -g @theme-background "light"

# 3. 选择同模式下的风格变体（可省略，默认为 default）
set -g @theme-style "default"

source ~/.local/dotfiles/tmux/tmux.conf
```

> 提示：只需要改 `@theme-background` 即可在 `dark` / `light` 间无缝切换，即使 `@theme-style` 保留着暗色模式下的特有风格（如 `tokyonight` 的 `night`、`edge` 的 `neon`），切到 `light` 时也会自动回退到亮色默认配色，无需同时修改 `@theme-style`。

## 致谢

- [Gruvbox Material](https://github.com/sainnhe/gruvbox-material)
- [Everforest](https://github.com/sainnhe/everforest)
- [Forest Night](https://github.com/sainnhe/forest-night)
- [Sonokai](https://github.com/sainnhe/sonokai)
- [Edge](https://github.com/sainnhe/edge)
- [TokyoNight](https://github.com/folke/tokyonight.nvim)

  _感谢 @sainnhe 和 @folke 提供了这么多丰富和优秀的主题_

- [Tmux theme](https://github.com/dweidner/tmux-theme)
- [Tmux Onedark Theme](https://github.com/odedlaz/tmux-onedark-theme)

  _感谢这两个项目从中学到了一些关于 tmux 主题的定义和优化_
