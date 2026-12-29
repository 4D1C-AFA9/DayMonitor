#!/usr/bin/env python3
"""在 Windows 上能做的静态自检。"""
import json
import plistlib
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
PROJECT_DIR = ROOT / "DayMonitor.xcodeproj"
PBXPROJ = PROJECT_DIR / "project.pbxproj"
SCHEME = PROJECT_DIR / "xcshareddata" / "xcschemes" / "DayMonitor.xcscheme"
INFO_PLIST = ROOT / "DayMonitor" / "Info.plist"

SWIFT_FILES = [
    "MonitorApp.swift",
    "Metrics.swift",
    "BackgroundSampler.swift",
    "MonitorModel.swift",
    "DashboardView.swift",
]

errors = []


def check(cond, msg):
    print(("PASS  " if cond else "FAIL  ") + msg)
    if not cond:
        errors.append(msg)


def main():
    for name in SWIFT_FILES:
        check((ROOT / "DayMonitor" / name).is_file(), f"源文件存在: {name}")

    pbx = PBXPROJ.read_text(encoding="utf-8") if PBXPROJ.is_file() else ""
    check(bool(pbx), "project.pbxproj 存在且非空")
    check(pbx.count("{") == pbx.count("}"), "pbxproj 花括号平衡")
    check("{{" not in pbx and "}}" not in pbx, "pbxproj 无残留占位符")
    check("INFOPLIST_FILE = DayMonitor/Info.plist;" in pbx, "pbxproj 指向 DayMonitor/Info.plist")
    check("GENERATE_INFOPLIST_FILE" not in pbx, "未使用自动生成的 Info.plist")

    ids = set(re.findall(r"\b[0-9A-F]{24}\b", pbx))
    check(len(ids) >= 20, f"pbxproj 含 24 位 UUID（{len(ids)} 个）")

    for name in SWIFT_FILES:
        check(f"{name} in Sources" in pbx, f"编译源包含: {name}")
        check(f"path = {name};" in pbx, f"文件引用指向: {name}")

    check("Assets.xcassets in Resources" in pbx, "资源阶段包含 Assets.xcassets")
    check("PRODUCT_BUNDLE_IDENTIFIER = com.daytodo.monitor;" in pbx, "Bundle ID 正确")
    check('productType = "com.apple.product-type.application";' in pbx, "产物类型为 iOS App")

    # Info.plist：后台任务标识符必须与源码一致
    try:
        info = plistlib.loads(INFO_PLIST.read_bytes())
        check(info.get("CFBundleDisplayName") == "设备监测", "显示名为 设备监测")
        check(set(info.get("UIBackgroundModes", [])) == {"fetch", "processing"}, "UIBackgroundModes 正确")
        permitted = info.get("BGTaskSchedulerPermittedIdentifiers", [])
        check(
            set(permitted) == {"com.daytodo.monitor.refresh", "com.daytodo.monitor.processing"},
            "BGTaskSchedulerPermittedIdentifiers 正确",
        )
        bg_source = (ROOT / "DayMonitor" / "BackgroundSampler.swift").read_text(encoding="utf-8")
        for identifier in permitted:
            check(identifier in bg_source, f"源码使用后台标识符: {identifier}")
        check("UILaunchScreen" in info, "含 UILaunchScreen")
        check(info.get("UISupportedInterfaceOrientations") == ["UIInterfaceOrientationPortrait"], "仅竖屏")
    except Exception as exc:  # noqa: BLE001
        check(False, f"Info.plist 解析失败: {exc}")

    for path in (ROOT / "DayMonitor" / "Assets.xcassets").rglob("Contents.json"):
        try:
            json.loads(path.read_text(encoding="utf-8"))
            check(True, f"JSON 合法: {path.parent.name}")
        except Exception as exc:  # noqa: BLE001
            check(False, f"JSON 非法: {path} -> {exc}")

    icon = ROOT / "DayMonitor" / "Assets.xcassets" / "AppIcon.appiconset" / "AppIcon.png"
    check(icon.is_file(), "AppIcon.png 存在")
    if icon.is_file():
        img = Image.open(icon)
        check(img.size == (1024, 1024), f"图标 1024x1024（实际 {img.size}）")
        check(img.mode == "RGB", f"图标无透明通道（模式 {img.mode}）")

    try:
        tree = ET.parse(SCHEME)
        check(True, "DayMonitor.xcscheme 是合法 XML")
        blueprint_ids = {
            el.attrib.get("BlueprintIdentifier")
            for el in tree.iter()
            if el.attrib.get("BlueprintIdentifier")
        }
        check(blueprint_ids.issubset(ids), "scheme 的 BlueprintIdentifier 属于工程 ID")
    except Exception as exc:  # noqa: BLE001
        check(False, f"scheme 解析失败: {exc}")

    workflow = ROOT / ".github" / "workflows" / "build-ipa.yml"
    check(workflow.is_file(), "GitHub Actions 工作流存在")
    if workflow.is_file():
        text = workflow.read_text(encoding="utf-8")
        check("xcodebuild" in text and "archive" in text, "工作流包含 xcodebuild archive")
        check("DayMonitor" in text, "工作流引用 DayMonitor 工程")
        check("CODE_SIGNING_ALLOWED=NO" in text, "工作流关闭签名")
        check("upload-artifact" in text, "工作流上传产物")
        check("macos-26" in text and "macos-15-intel" in text, "工作流使用多 runner 矩阵")

    print()
    if errors:
        print(f"共 {len(errors)} 项未通过：")
        for item in errors:
            print("  - " + item)
        sys.exit(1)
    print("全部静态检查通过（真正编译仍需在 macOS / CI 上完成）")


if __name__ == "__main__":
    main()
