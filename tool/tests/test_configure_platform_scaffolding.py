import plistlib
import sys
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from configure_platform_scaffolding import configure_platform_scaffolding  # noqa: E402


ANDROID_NS = "{http://schemas.android.com/apk/res/android}"


class PlatformScaffoldingTest(unittest.TestCase):
    def _make_generated_project(self, root: Path) -> None:
        theme = root / "lib/core/theme/hosseini_theme.dart"
        theme.parent.mkdir(parents=True)
        theme.write_text(
            "enum HosseiniPalette { sageGreen }\\n"
            "class HosseiniPaletteColors {\\n"
            "  const HosseiniPaletteColors({required this.canvas});\\n"
            "  final Color canvas;\\n"
            "}\\n"
            "final palette = switch (value) {\\n"
            "  HosseiniPalette.sageGreen => const HosseiniPaletteColors(\\n"
            "    canvas: Color(0xFFF1F4F7),\\n"
            "  ),\\n"
            "};",
            encoding="utf-8",
        )

        android = root / "android/app/src/main"
        activity = android / "kotlin/com/example/hosseini_app/MainActivity.kt"
        activity.parent.mkdir(parents=True)
        activity.write_text(
            "package com.example.hosseini_app\nclass MainActivity\n",
            encoding="utf-8",
        )
        values = android / "res/values"
        values.mkdir(parents=True)
        (values / "colors.xml").write_text(
            '<resources><color name="existing">#FFFFFF</color></resources>',
            encoding="utf-8",
        )
        (values / "styles.xml").write_text(
            '<resources><style name="LaunchTheme" '
            'parent="@android:style/Theme.Light.NoTitleBar">'
            '<item name="android:forceDarkAllowed">false</item></style>'
            '<style name="NormalTheme" parent="@android:style/Theme.Light"/>'
            '</resources>',
            encoding="utf-8",
        )
        night = android / "res/values-night"
        night.mkdir(parents=True)
        (night / "styles.xml").write_text(
            '<resources><style name="LaunchTheme" '
            'parent="@android:style/Theme.Black.NoTitleBar"/></resources>',
            encoding="utf-8",
        )

        ios = root / "ios/Runner"
        (ios / "Base.lproj").mkdir(parents=True)
        with (ios / "Info.plist").open("wb") as target:
            plistlib.dump({"CFBundleName": "hosseini_app"}, target)
        (ios / "AppDelegate.swift").write_text(
            "func application(_ application: UIApplication, "
            "didFinishLaunchingWithOptions options: [AnyHashable: Any]?) -> Bool {\n"
            "  return true\n}\n",
            encoding="utf-8",
        )
        (ios / "Base.lproj/LaunchScreen.storyboard").write_text(
            '<?xml version="1.0" encoding="UTF-8"?>'
            '<document><scenes><scene><objects><viewController>'
            '<view key="view"><subviews><imageView image="LaunchImage"/>'
            '</subviews><color key="backgroundColor" white="1" alpha="1"/>'
            '<constraints/></view></viewController></objects></scene></scenes>'
            '<resources><image name="LaunchImage"/></resources></document>',
            encoding="utf-8",
        )

    def test_native_launch_files_are_flat_and_script_is_idempotent(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            self._make_generated_project(root)

            configure_platform_scaffolding(root)
            launch_paths = [
                "android/app/src/main/res/values/colors.xml",
                "android/app/src/main/res/drawable/launch_background.xml",
                "android/app/src/main/res/drawable/launch_splash_transparent.xml",
                "android/app/src/main/res/values/styles.xml",
                "android/app/src/main/res/values-v31/styles.xml",
                "android/app/src/main/res/values-night-v31/styles.xml",
                "ios/Runner/Base.lproj/LaunchScreen.storyboard",
            ]
            first_run = {
                path: (root / path).read_bytes() for path in launch_paths
            }

            configure_platform_scaffolding(root)
            second_run = {
                path: (root / path).read_bytes() for path in launch_paths
            }
            self.assertEqual(first_run, second_run)

            colors = ET.parse(root / launch_paths[0]).getroot()
            self.assertEqual(
                colors.find("./color[@name='launch_background']").text,
                "#F1F4F7",
            )

            legacy = ET.parse(root / launch_paths[1]).getroot()
            self.assertEqual(len(list(legacy)), 1)
            self.assertEqual(len(list(legacy.find("./item"))), 1)
            self.assertEqual(
                legacy.find("./item/color").get(f"{ANDROID_NS}color"),
                "@color/launch_background",
            )

            transparent = ET.parse(root / launch_paths[2]).getroot()
            self.assertEqual(
                transparent.find("./solid").get(f"{ANDROID_NS}color"),
                "#00000000",
            )

            android_12 = ET.parse(root / launch_paths[4]).getroot()
            launch_theme = android_12.find("./style[@name='LaunchTheme']")
            self.assertEqual(
                launch_theme.find("./item[@name='android:windowSplashScreenBackground']").text,
                "@color/launch_background",
            )
            self.assertEqual(
                launch_theme.find("./item[@name='android:windowSplashScreenAnimatedIcon']").text,
                "@drawable/launch_splash_transparent",
            )
            self.assertEqual(
                launch_theme.find("./item[@name='android:windowSplashScreenIconBackgroundColor']").text,
                "@color/launch_background",
            )
            self.assertEqual(
                launch_theme.find("./item[@name='android:forceDarkAllowed']").text,
                "false",
            )

            storyboard = ET.parse(root / launch_paths[6]).getroot()
            launch_view = storyboard.find(".//view[@key='view']")
            self.assertIsNone(launch_view.find("./subviews"))
            self.assertIsNone(launch_view.find("./constraints"))
            self.assertEqual(launch_view.find("./color[@key='backgroundColor']").get("red"), "0.945098")
            self.assertFalse(storyboard.findall(".//imageView"))
            self.assertFalse(storyboard.findall("./resources/image"))


if __name__ == "__main__":
    unittest.main()
