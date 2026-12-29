#!/usr/bin/env python3
"""
使用 macOS CoreGraphics 私有 API（CGSConfigureDisplayEnabled）
对指定外接显示器执行软断开 / 重连，以及状态查询。
"""

import argparse
import ctypes
import ctypes.util
import sys
from pathlib import Path
from typing import List, Optional, Tuple

# 默认目标：LG ULTRAGEAR
DEFAULT_VENDOR = 7789
DEFAULT_MODEL = 23661
DEFAULT_SERIAL = 337163
DEFAULT_STATE_FILE = Path.home() / ".lg-display-id"

# CGConfigureOption
K_CG_CONFIGURE_FOR_APP_ONLY = 0
K_CG_CONFIGURE_FOR_SESSION = 1
K_CG_CONFIGURE_PERMANENTLY = 2

MAX_DISPLAYS = 32


class CoreGraphics:
    def __init__(self) -> None:
        cg_path = ctypes.util.find_library("CoreGraphics")
        if not cg_path:
            raise RuntimeError("找不到 CoreGraphics framework")
        self.lib = ctypes.CDLL(cg_path)

        if not hasattr(self.lib, "CGSConfigureDisplayEnabled"):
            raise RuntimeError("当前 macOS 版本缺少 CGSConfigureDisplayEnabled 符号")

        self.lib.CGGetOnlineDisplayList.argtypes = [
            ctypes.c_uint32,
            ctypes.POINTER(ctypes.c_uint32),
            ctypes.POINTER(ctypes.c_uint32),
        ]
        self.lib.CGGetOnlineDisplayList.restype = ctypes.c_int32

        self.lib.CGGetActiveDisplayList.argtypes = [
            ctypes.c_uint32,
            ctypes.POINTER(ctypes.c_uint32),
            ctypes.POINTER(ctypes.c_uint32),
        ]
        self.lib.CGGetActiveDisplayList.restype = ctypes.c_int32

        self.lib.CGDisplayVendorNumber.argtypes = [ctypes.c_uint32]
        self.lib.CGDisplayVendorNumber.restype = ctypes.c_uint32

        self.lib.CGDisplayModelNumber.argtypes = [ctypes.c_uint32]
        self.lib.CGDisplayModelNumber.restype = ctypes.c_uint32

        self.lib.CGDisplaySerialNumber.argtypes = [ctypes.c_uint32]
        self.lib.CGDisplaySerialNumber.restype = ctypes.c_uint32

        self.lib.CGDisplayIsOnline.argtypes = [ctypes.c_uint32]
        self.lib.CGDisplayIsOnline.restype = ctypes.c_bool

        self.lib.CGDisplayIsActive.argtypes = [ctypes.c_uint32]
        self.lib.CGDisplayIsActive.restype = ctypes.c_bool

        self.lib.CGDisplayIsBuiltin.argtypes = [ctypes.c_uint32]
        self.lib.CGDisplayIsBuiltin.restype = ctypes.c_bool

        self.lib.CGBeginDisplayConfiguration.argtypes = [ctypes.POINTER(ctypes.c_void_p)]
        self.lib.CGBeginDisplayConfiguration.restype = ctypes.c_int32

        self.lib.CGSConfigureDisplayEnabled.argtypes = [
            ctypes.c_void_p,
            ctypes.c_uint32,
            ctypes.c_bool,
        ]
        self.lib.CGSConfigureDisplayEnabled.restype = ctypes.c_int32

        self.lib.CGCompleteDisplayConfiguration.argtypes = [
            ctypes.c_void_p,
            ctypes.c_uint32,
        ]
        self.lib.CGCompleteDisplayConfiguration.restype = ctypes.c_int32

        self.lib.CGCancelDisplayConfiguration.argtypes = [ctypes.c_void_p]
        self.lib.CGCancelDisplayConfiguration.restype = ctypes.c_int32

    def online_displays(self) -> List[int]:
        arr = (ctypes.c_uint32 * MAX_DISPLAYS)()
        count = ctypes.c_uint32(0)
        err = self.lib.CGGetOnlineDisplayList(MAX_DISPLAYS, arr, ctypes.byref(count))
        if err != 0:
            raise RuntimeError(f"CGGetOnlineDisplayList 失败，错误码：{err}")
        return [int(arr[i]) for i in range(count.value)]

    def active_displays(self) -> List[int]:
        arr = (ctypes.c_uint32 * MAX_DISPLAYS)()
        count = ctypes.c_uint32(0)
        err = self.lib.CGGetActiveDisplayList(MAX_DISPLAYS, arr, ctypes.byref(count))
        if err != 0:
            raise RuntimeError(f"CGGetActiveDisplayList 失败，错误码：{err}")
        return [int(arr[i]) for i in range(count.value)]

    def info(self, display_id: int) -> dict:
        return {
            "id": display_id,
            "vendor": int(self.lib.CGDisplayVendorNumber(display_id)),
            "model": int(self.lib.CGDisplayModelNumber(display_id)),
            "serial": int(self.lib.CGDisplaySerialNumber(display_id)),
            "online": bool(self.lib.CGDisplayIsOnline(display_id)),
            "active": bool(self.lib.CGDisplayIsActive(display_id)),
            "builtin": bool(self.lib.CGDisplayIsBuiltin(display_id)),
        }

    def set_enabled(self, display_id: int, enabled: bool, option: int) -> Tuple[bool, int]:
        config = ctypes.c_void_p()
        err = self.lib.CGBeginDisplayConfiguration(ctypes.byref(config))
        if err != 0:
            return False, int(err)

        err = self.lib.CGSConfigureDisplayEnabled(config, display_id, enabled)
        if err != 0:
            self.lib.CGCancelDisplayConfiguration(config)
            return False, int(err)

        err = self.lib.CGCompleteDisplayConfiguration(config, option)
        if err != 0:
            return False, int(err)

        return True, 0


def find_target(
    cg: CoreGraphics, vendor: int, model: int, serial: int
) -> Optional[dict]:
    for did in cg.online_displays():
        info = cg.info(did)
        if (
            info["vendor"] == vendor
            and info["model"] == model
            and info["serial"] == serial
        ):
            return info
    return None


def save_display_id(state_file: Path, display_id: int) -> None:
    state_file.write_text(f"{display_id}\n", encoding="utf-8")


def load_display_id(state_file: Path) -> Optional[int]:
    if not state_file.is_file():
        return None
    raw = state_file.read_text(encoding="utf-8").strip()
    if raw.isdigit():
        return int(raw)
    return None


def cmd_list(cg: CoreGraphics) -> int:
    displays = cg.online_displays()
    if not displays:
        print("当前未检测到在线显示器")
        return 0
    for did in displays:
        info = cg.info(did)
        print(
            f"displayID={info['id']} vendor={info['vendor']} model={info['model']} "
            f"serial={info['serial']} online={info['online']} "
            f"active={info['active']} builtin={info['builtin']}"
        )
    return 0


def cmd_status(
    cg: CoreGraphics, vendor: int, model: int, serial: int, state_file: Path
) -> int:
    target = find_target(cg, vendor, model, serial)
    if target is None:
        saved_id = load_display_id(state_file)
        if saved_id is not None:
            print(f"off (not online, saved displayID={saved_id})")
        else:
            print("missing")
        return 0
    state = "on" if target["active"] else "off"
    print(f"{state} (displayID={target['id']}, online={target['online']})")
    return 0


def cmd_on(
    cg: CoreGraphics,
    vendor: int,
    model: int,
    serial: int,
    state_file: Path,
    option: int,
) -> int:
    target = find_target(cg, vendor, model, serial)
    if target is not None:
        save_display_id(state_file, target["id"])
        if target["active"]:
            return 0
        display_id = target["id"]
    else:
        saved_id = load_display_id(state_file)
        if saved_id is None:
            print(
                f"错误：未找到目标显示器 (vendor={vendor}, model={model}, serial={serial})，"
                f"且无缓存 displayID：{state_file}",
                file=sys.stderr,
            )
            return 1
        display_id = saved_id

    ok, err = cg.set_enabled(display_id, True, option)
    if not ok:
        print(
            f"错误：无法启用显示器 displayID={display_id}，CGError={err}",
            file=sys.stderr,
        )
        return 1

    # 启用后再刷新一次，确认显示器已回到在线/激活状态
    updated = find_target(cg, vendor, model, serial)
    if updated is not None:
        save_display_id(state_file, updated["id"])
    return 0


def cmd_off(
    cg: CoreGraphics,
    vendor: int,
    model: int,
    serial: int,
    state_file: Path,
    option: int,
) -> int:
    target = find_target(cg, vendor, model, serial)
    if target is None:
        # 已经不在在线列表中，视为已断开（幂等）
        return 0

    display_id = target["id"]
    save_display_id(state_file, display_id)

    if not target["active"]:
        return 0

    other_active = [did for did in cg.active_displays() if did != display_id]
    if not other_active:
        print(
            "错误：当前只剩这一台活跃显示器，已阻止软断开以避免黑屏",
            file=sys.stderr,
        )
        return 1

    ok, err = cg.set_enabled(display_id, False, option)
    if not ok:
        print(
            f"错误：无法软断开显示器 displayID={display_id}，CGError={err}",
            file=sys.stderr,
        )
        return 1

    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="使用 CGSConfigureDisplayEnabled 软断开或重连指定显示器"
    )
    parser.add_argument("action", choices=["on", "off", "status", "list"])
    parser.add_argument("--vendor", type=int, default=DEFAULT_VENDOR)
    parser.add_argument("--model", type=int, default=DEFAULT_MODEL)
    parser.add_argument("--serial", type=int, default=DEFAULT_SERIAL)
    parser.add_argument("--state-file", type=Path, default=DEFAULT_STATE_FILE)
    parser.add_argument(
        "--permanent",
        action="store_true",
        help="使用 kCGConfigurePermanently（默认使用会话级 kCGConfigureForSession）",
    )
    return parser


def main() -> int:
    args = build_parser().parse_args()
    option = K_CG_CONFIGURE_PERMANENTLY if args.permanent else K_CG_CONFIGURE_FOR_SESSION
    cg = CoreGraphics()

    if args.action == "list":
        return cmd_list(cg)
    if args.action == "status":
        return cmd_status(cg, args.vendor, args.model, args.serial, args.state_file)
    if args.action == "on":
        return cmd_on(cg, args.vendor, args.model, args.serial, args.state_file, option)
    if args.action == "off":
        return cmd_off(cg, args.vendor, args.model, args.serial, args.state_file, option)
    return 1


if __name__ == "__main__":
    sys.exit(main())
