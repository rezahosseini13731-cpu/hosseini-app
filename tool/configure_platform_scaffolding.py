#!/usr/bin/env python3
"""Configure generated mobile platform metadata and native contact handoff."""
from pathlib import Path
import plistlib

configured = False

info_plist = Path("ios/Runner/Info.plist")
if info_plist.is_file():
    with info_plist.open("rb") as source:
        settings = plistlib.load(source)
    settings["NSPhotoLibraryUsageDescription"] = (
        "برای افزودن عکس‌های انتخابی شما به پرونده ملک، دسترسی به گالری لازم است."
    )
    with info_plist.open("wb") as target:
        plistlib.dump(settings, target, sort_keys=False)

    app_delegate = Path("ios/Runner/AppDelegate.swift")
    if app_delegate.is_file():
        source = app_delegate.read_text()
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
            app_delegate.write_text(source)
    configured = True

android_activity = Path("android/app/src/main/kotlin/com/example/hosseini_app/MainActivity.kt")
if android_activity.is_file():
    source = android_activity.read_text()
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
        android_activity.write_text(source)
    configured = True

if not configured:
    raise SystemExit("No generated Android or iOS platform files were found. Run flutter create first.")

print("Configured mobile photo-library metadata and contact handoff channels.")
