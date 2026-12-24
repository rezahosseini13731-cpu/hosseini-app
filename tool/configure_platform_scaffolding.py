#!/usr/bin/env python3
"""Configure generated mobile platform metadata, native launch surfaces and contact handoff."""
from pathlib import Path
import copy
import plistlib
import re
import xml.etree.ElementTree as ET

ANDROID_NS = "http://schemas.android.com/apk/res/android"
ET.register_namespace("android", ANDROID_NS)


def _write_xml(path: Path, root: ET.Element) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    ET.indent(root, space="    ")
    path.write_text(
        ET.tostring(root, encoding="unicode", xml_declaration=True) + "\n",
        encoding="utf-8",
    )


def _canvas_hex(root: Path) -> str:
    # Native launch colors must always match HColors.canvas in Flutter.
    theme_path = root / "lib/core/theme/hosseini_theme.dart"
    source = theme_path.read_text(encoding="utf-8")
    # Current themes store canvas in the default sage palette; retain support
    # for older branches that still expose a static HColors.canvas constant.
    palette = re.search(
        r"HosseiniPalette\.sageGreen\s*=>\s*const\s+HosseiniPaletteColors\((.*?)\n\s*\),",
        source,
        re.DOTALL,
    )
    match = (
        re.search(r"\bcanvas\s*:\s*Color\(0xFF([0-9A-Fa-f]{6})\)", palette.group(1))
        if palette is not None
        else None
    )
    if match is None:
        match = re.search(
            r"static\s+const\s+canvas\s*=\s*Color\(0xFF([0-9A-Fa-f]{6})\)",
            source,
        )
    if match is None:
        raise SystemExit(f"Could not read the default HColors.canvas from {theme_path}.")
    return f"#{match.group(1).upper()}"


def _ensure_color_resource(path: Path, color_hex: str) -> None:
    if path.is_file():
        resources = ET.parse(path).getroot()
    else:
        resources = ET.Element("resources")
    color = resources.find("./color[@name='launch_background']")
    if color is None:
        color = ET.SubElement(resources, "color", {"name": "launch_background"})
    color.text = color_hex
    _write_xml(path, resources)


def _ensure_style(
    path: Path,
    parent: str,
    items: dict[str, str],
    base_style_path: Path | None = None,
) -> None:
    if path.is_file():
        resources = ET.parse(path).getroot()
    else:
        resources = ET.Element("resources")
        if base_style_path is not None and base_style_path.is_file():
            base_resources = ET.parse(base_style_path).getroot()
            base_style = base_resources.find("./style[@name='LaunchTheme']")
            if base_style is not None:
                resources.append(copy.deepcopy(base_style))
    style = resources.find("./style[@name='LaunchTheme']")
    if style is None:
        style = ET.SubElement(
            resources, "style", {"name": "LaunchTheme", "parent": parent}
        )
    elif "parent" not in style.attrib:
        style.set("parent", parent)

    for name, value in items.items():
        item = style.find(f"./item[@name='{name}']")
        if item is None:
            item = ET.SubElement(style, "item", {"name": name})
        item.text = value
    _write_xml(path, resources)


def _launch_theme_parent(path: Path) -> str:
    if path.is_file():
        resources = ET.parse(path).getroot()
        style = resources.find("./style[@name='LaunchTheme']")
        if style is not None and style.get("parent"):
            return style.get("parent", "@android:style/Theme.Light.NoTitleBar")
    return "@android:style/Theme.Light.NoTitleBar"


def _configure_android(root: Path, color_hex: str) -> None:
    manifest = root / "android/app/src/main/AndroidManifest.xml"
    if manifest.is_file():
        document = ET.parse(manifest)
        application = document.getroot().find("application")
        if application is None:
            raise SystemExit(f"Could not locate the Android application element in {manifest}.")
        application.set(f"{{{ANDROID_NS}}}label", "HOSSEINI")
        _write_xml(manifest, document.getroot())

    resources = root / "android/app/src/main/res"
    values = resources / "values"
    _ensure_color_resource(values / "colors.xml", color_hex)

    launch_background = ET.Element("layer-list")
    item = ET.SubElement(launch_background, "item")
    ET.SubElement(
        item,
        "color",
        {f"{{{ANDROID_NS}}}color": "@color/launch_background"},
    )
    _write_xml(resources / "drawable/launch_background.xml", launch_background)

    transparent_icon = ET.Element("shape")
    ET.SubElement(
        transparent_icon,
        "size",
        {
            f"{{{ANDROID_NS}}}width": "1dp",
            f"{{{ANDROID_NS}}}height": "1dp",
        },
    )
    ET.SubElement(
        transparent_icon,
        "solid",
        {f"{{{ANDROID_NS}}}color": "#00000000"},
    )
    _write_xml(
        resources / "drawable/launch_splash_transparent.xml",
        transparent_icon,
    )

    base_styles = values / "styles.xml"
    base_parent = _launch_theme_parent(base_styles)
    _ensure_style(
        base_styles,
        base_parent,
        {"android:windowBackground": "@drawable/launch_background"},
    )

    splash_items = {
        "android:windowBackground": "@color/launch_background",
        "android:windowSplashScreenBackground": "@color/launch_background",
        "android:windowSplashScreenAnimatedIcon": "@drawable/launch_splash_transparent",
        "android:windowSplashScreenIconBackgroundColor": "@color/launch_background",
    }
    v31_styles = resources / "values-v31/styles.xml"
    _ensure_style(v31_styles, base_parent, splash_items, base_styles)

    night_styles = resources / "values-night/styles.xml"
    if night_styles.is_file():
        night_parent = _launch_theme_parent(night_styles)
        _ensure_style(
            resources / "values-night-v31/styles.xml",
            night_parent,
            splash_items,
            night_styles,
        )


def _configure_ios(root: Path, color_hex: str) -> None:
    storyboard = root / "ios/Runner/Base.lproj/LaunchScreen.storyboard"
    if not storyboard.is_file():
        return

    document = ET.parse(storyboard)
    storyboard_root = document.getroot()
    launch_view = storyboard_root.find(".//view[@key='view']")
    if launch_view is None:
        raise SystemExit(f"Could not locate the launch root view in {storyboard}.")

    # The native iOS launch screen must contain only its flat background.
    for child in list(launch_view):
        if child.tag in {"subviews", "constraints"}:
            launch_view.remove(child)

    red = int(color_hex[1:3], 16) / 255
    green = int(color_hex[3:5], 16) / 255
    blue = int(color_hex[5:7], 16) / 255
    background = launch_view.find("./color[@key='backgroundColor']")
    if background is None:
        background = ET.SubElement(
            launch_view, "color", {"key": "backgroundColor"}
        )
    background.attrib.clear()
    background.attrib.update(
        {
            "key": "backgroundColor",
            "red": f"{red:.6f}",
            "green": f"{green:.6f}",
            "blue": f"{blue:.6f}",
            "alpha": "1",
            "colorSpace": "custom",
            "customColorSpace": "sRGB",
        }
    )

    resources = storyboard_root.find("./resources")
    if resources is not None:
        for image in list(resources.findall("./image")):
            resources.remove(image)
    _write_xml(storyboard, storyboard_root)


def configure_platform_scaffolding(root: Path = Path(".")) -> None:
    configured = False
    color_hex = _canvas_hex(root)

    info_plist = root / "ios/Runner/Info.plist"
    if info_plist.is_file():
        with info_plist.open("rb") as source:
            settings = plistlib.load(source)
        settings["CFBundleDisplayName"] = "HOSSEINI"
        settings["NSPhotoLibraryUsageDescription"] = (
            "برای افزودن عکس‌های انتخابی شما به پرونده ملک، دسترسی به گالری لازم است."
        )
        with info_plist.open("wb") as target:
            plistlib.dump(settings, target, sort_keys=False)

        _configure_ios(root, color_hex)
        app_delegate = root / "ios/Runner/AppDelegate.swift"
        if app_delegate.is_file():
            source = app_delegate.read_text(encoding="utf-8")
            marker = "hosseini/communication"
            if marker not in source:
                scene_method = "func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {"
                if scene_method in source:
                    channel = '''
    let communication = FlutterMethodChannel(
      name: "hosseini/communication",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    communication.setMethodCallHandler { call, result in
      guard call.method == "open",
            let arguments = call.arguments as? [String: Any],
            let raw = arguments["uri"] as? String,
            let url = URL(string: raw),
            let scheme = url.scheme else {
        result(FlutterError(code: "invalid_uri", message: "A valid contact URI is required.", details: nil))
        return
      }
      let host = url.host?.lowercased() ?? ""
      let isPhoneAction = ["tel", "sms"].contains(scheme)
      let isSocialAction = scheme == "https" &&
        ["t.me", "instagram.com", "www.instagram.com"].contains(host)
      guard isPhoneAction || isSocialAction else {
        result(FlutterError(code: "invalid_uri", message: "Only tel, sms, Telegram and Instagram links are supported.", details: nil))
        return
      }
      UIApplication.shared.open(url, options: [:]) { opened in
        result(opened)
      }
    }
'''
                    body_start = source.find("{", source.find(scene_method))
                    registration = "GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)"
                    registration_end = source.find(registration, body_start)
                    insertion = registration_end + len(registration) if registration_end >= 0 else body_start
                    source = source[:insertion] + "\n" + channel + source[insertion:]
                else:
                    channel = '''
    if let controller = window?.rootViewController as? FlutterViewController {
      let communication = FlutterMethodChannel(
        name: "hosseini/communication",
        binaryMessenger: controller.binaryMessenger
      )
      communication.setMethodCallHandler { call, result in
        guard call.method == "open",
              let arguments = call.arguments as? [String: Any],
              let raw = arguments["uri"] as? String,
              let url = URL(string: raw),
              let scheme = url.scheme else {
          result(FlutterError(code: "invalid_uri", message: "A valid contact URI is required.", details: nil))
          return
        }
        let host = url.host?.lowercased() ?? ""
        let isPhoneAction = ["tel", "sms"].contains(scheme)
        let isSocialAction = scheme == "https" &&
          ["t.me", "instagram.com", "www.instagram.com"].contains(host)
        guard isPhoneAction || isSocialAction else {
          result(FlutterError(code: "invalid_uri", message: "Only tel, sms, Telegram and Instagram links are supported.", details: nil))
          return
        }
        UIApplication.shared.open(url, options: [:]) { opened in
          result(opened)
        }
      }
    }
'''
                    launch_marker = "didFinishLaunchingWithOptions"
                    launch_index = source.find(launch_marker)
                    body_start = source.find("{", launch_index)
                    if launch_index < 0 or body_start < 0:
                        raise SystemExit(f"Could not locate supported Flutter engine callback in {app_delegate}.")
                    source = source[:body_start + 1] + "\n" + channel + source[body_start + 1:]
                app_delegate.write_text(source, encoding="utf-8")
        configured = True

    android_activity = (
        root
        / "android/app/src/main/kotlin/com/example/hosseini_app/MainActivity.kt"
    )
    if android_activity.is_file():
        _configure_android(root, color_hex)
        source = android_activity.read_text(encoding="utf-8")
        if "hosseini/communication" not in source:
            source = """package com.example.hosseini_app

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hosseini/communication")
            .setMethodCallHandler { call, result ->
                if (call.method != "open") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val raw = call.argument<String>("uri")
                val uri = raw?.let { Uri.parse(it) }
                val intent = if (uri == null) null else when {
                    uri.scheme == "tel" -> Intent(Intent.ACTION_DIAL, uri)
                    uri.scheme == "sms" -> Intent(Intent.ACTION_SENDTO, uri)
                    uri.scheme == "https" && uri.host?.lowercase()?.let {
                        it in setOf("t.me", "instagram.com", "www.instagram.com")
                    } == true -> Intent(Intent.ACTION_VIEW, uri)
                    else -> null
                }
                if (intent == null) {
                    result.error("invalid_uri", "Only tel, sms, Telegram and Instagram links are supported.", null)
                    return@setMethodCallHandler
                }
                try {
                    startActivity(intent)
                    result.success(true)
                } catch (error: Exception) {
                    result.error("launch_failed", error.message, null)
                }
            }
    }
}
"""
            android_activity.write_text(source, encoding="utf-8")
        configured = True

    if not configured:
        raise SystemExit(
            "No generated Android or iOS platform files were found. Run flutter create first."
        )

    print("Configured mobile launch surfaces, photo-library metadata and contact handoff channels.")


if __name__ == "__main__":
    configure_platform_scaffolding()
