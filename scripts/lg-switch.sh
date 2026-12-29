#!/bin/bash

set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DISPLAY_NAME="LG ULTRAGEAR"
DISPLAY_VENDOR="7789"
DISPLAY_MODEL="23661"
DISPLAY_SERIAL="337163"
DISPLAY_AN_SERIAL="311NTFA9X163"
DISPLAY_BASIC_SELECTOR="basic=${DISPLAY_VENDOR}:${DISPLAY_MODEL}:${DISPLAY_SERIAL}"
DISPLAY_SERIAL_SELECTOR="serial=${DISPLAY_AN_SERIAL}"
DISPLAY_TOGGLE="$SCRIPT_DIR/lg-display-toggle.py"
PYTHON_BIN="/usr/bin/python3"
STATE_FILE="$HOME/.lg-display-mode"

# LG Alternate DDC input values (decimal for m1ddc input-alt)
INPUT_MAC="208"       # 0xD0: DisplayPort 1
INPUT_PS4="144"       # 0x90: HDMI 1
INPUT_SWITCH="145"    # 0x91: HDMI 2

# macOS audio output device names
AUDIO_MAC="LG ULTRAGEAR"
AUDIO_OTHER="LG HDR 4K"

# --------------------------------------------------
# Find dependencies
# --------------------------------------------------

find_m1ddc() {
    if command -v m1ddc >/dev/null 2>&1; then
        command -v m1ddc
        return 0
    fi

    if [ -x "/opt/homebrew/bin/m1ddc" ]; then
        echo "/opt/homebrew/bin/m1ddc"
        return 0
    fi

    if [ -x "/usr/local/bin/m1ddc" ]; then
        echo "/usr/local/bin/m1ddc"
        return 0
    fi

    return 1
}

DDC_CLI="$(find_m1ddc)" || {
    echo "错误：找不到 m1ddc"
    echo "请先安装：brew install m1ddc"
    exit 1
}

if [ ! -f "$DISPLAY_TOGGLE" ]; then
    echo "错误：找不到显示器软断开工具：$DISPLAY_TOGGLE"
    exit 1
fi

if [ ! -x "$PYTHON_BIN" ]; then
    PYTHON_BIN="$(command -v python3 || true)"
fi

if [ -z "$PYTHON_BIN" ]; then
    echo "错误：找不到 python3"
    exit 1
fi

find_audio_cli() {
    if command -v SwitchAudioSource >/dev/null 2>&1; then
        command -v SwitchAudioSource
        return 0
    fi

    if [ -x "/opt/homebrew/bin/SwitchAudioSource" ]; then
        echo "/opt/homebrew/bin/SwitchAudioSource"
        return 0
    fi

    if [ -x "/usr/local/bin/SwitchAudioSource" ]; then
        echo "/usr/local/bin/SwitchAudioSource"
        return 0
    fi

    return 1
}

AUDIO_CLI="$(find_audio_cli)" || {
    echo "错误：找不到 SwitchAudioSource"
    echo "请先安装：brew install switchaudio-osx"
    exit 1
}

# --------------------------------------------------
# Helpers
# --------------------------------------------------

save_state() {
    printf '%s\n' "$1" > "$STATE_FILE"
}

get_saved_state() {
    if [ -f "$STATE_FILE" ]; then
        cat "$STATE_FILE"
    else
        echo "mac"
    fi
}

connect_lg() {
    "$PYTHON_BIN" "$DISPLAY_TOGGLE" \
        --vendor "$DISPLAY_VENDOR" \
        --model "$DISPLAY_MODEL" \
        --serial "$DISPLAY_SERIAL" \
        on
}

disconnect_lg() {
    "$PYTHON_BIN" "$DISPLAY_TOGGLE" \
        --vendor "$DISPLAY_VENDOR" \
        --model "$DISPLAY_MODEL" \
        --serial "$DISPLAY_SERIAL" \
        off
}

set_input() {
    local input="$1"

    "$DDC_CLI" display "$DISPLAY_BASIC_SELECTOR" set input-alt "$input" >/dev/null || \
        "$DDC_CLI" display "$DISPLAY_SERIAL_SELECTOR" set input-alt "$input" >/dev/null
}

set_audio_output() {
    local device="$1"

    "$AUDIO_CLI" -s "$device" -t output >/dev/null || {
        echo "错误：无法把 macOS 音频输出切换到：$device"
        return 1
    }

    echo "✓ 音频输出：$device"
}

# --------------------------------------------------
# Modes
# --------------------------------------------------

switch_to_mac() {
    echo "正在切换：Mac"

    # The LG may currently be soft-disconnected.
    # Reconnect first so the DP/DDC path can become available again.
    connect_lg || {
        echo "错误：无法恢复 LG 显示器连接"
        return 1
    }

    sleep 2

    set_input "$INPUT_MAC" || {
        echo "错误：无法切换 LG 到 DisplayPort"
        return 1
    }

    sleep 1

    set_audio_output "$AUDIO_MAC" || {
        return 1
    }

    save_state "mac"
    echo "✓ 已切换到 Mac / DisplayPort"
}

switch_to_ps4() {
    echo "正在切换：PS4"

    # Ensure DDC is available before changing input.
    connect_lg || {
        echo "错误：无法恢复 LG 显示器连接"
        return 1
    }

    sleep 1

    set_input "$INPUT_PS4" || {
        echo "错误：无法切换 LG 到 HDMI 1"
        return 1
    }

    sleep 1

    set_audio_output "$AUDIO_OTHER" || {
        return 1
    }

    sleep 1

    disconnect_lg || {
        echo "错误：LG 已切到 PS4，但无法从 macOS 中断开"
        return 1
    }

    save_state "ps4"
    echo "✓ 已切换到 PS4 / HDMI 1"
}

switch_to_switch() {
    echo "正在切换：Nintendo Switch"

    # Ensure DDC is available before changing input.
    connect_lg || {
        echo "错误：无法恢复 LG 显示器连接"
        return 1
    }

    sleep 1

    set_input "$INPUT_SWITCH" || {
        echo "错误：无法切换 LG 到 HDMI 2"
        return 1
    }

    sleep 1

    set_audio_output "$AUDIO_OTHER" || {
        return 1
    }

    sleep 1

    disconnect_lg || {
        echo "错误：LG 已切到 Switch，但无法从 macOS 中断开"
        return 1
    }

    save_state "switch"
    echo "✓ 已切换到 Nintendo Switch / HDMI 2"
}

switch_next() {
    local current
    current="$(get_saved_state)"

    case "$current" in
        mac)
            switch_to_ps4
            ;;
        ps4)
            switch_to_switch
            ;;
        switch)
            switch_to_mac
            ;;
        *)
            echo "检测到未知状态：$current"
            echo "将状态重置并切换到 Mac。"
            switch_to_mac
            ;;
    esac
}

show_status() {
    echo "保存的模式：$(get_saved_state)"
    echo "状态文件：$STATE_FILE"
    echo "显示器状态：$("$PYTHON_BIN" "$DISPLAY_TOGGLE" --vendor "$DISPLAY_VENDOR" --model "$DISPLAY_MODEL" --serial "$DISPLAY_SERIAL" status)"
}

show_usage() {
    cat <<EOF
用法：
  $0 mac       切换到 Mac / DisplayPort
  $0 ps4       切换到 PS4 / HDMI 1
  $0 switch    切换到 Nintendo Switch / HDMI 2
  $0 next      循环切换：Mac -> PS4 -> Switch -> Mac
  $0 status    显示脚本保存的当前模式

不带参数时默认执行 next。
EOF
}

# --------------------------------------------------
# Entry
# --------------------------------------------------

MODE="${1:-next}"

case "$MODE" in
    mac)
        switch_to_mac
        ;;
    ps4)
        switch_to_ps4
        ;;
    switch)
        switch_to_switch
        ;;
    next)
        switch_next
        ;;
    status)
        show_status
        ;;
    -h|--help|help)
        show_usage
        ;;
    *)
        echo "错误：未知模式 '$MODE'"
        echo
        show_usage
        exit 1
        ;;
esac


