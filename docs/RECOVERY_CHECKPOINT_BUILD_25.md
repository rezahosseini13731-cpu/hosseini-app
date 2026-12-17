# HOSSEINI REAL ESTATE — Recovery Checkpoint: Build #25

**Record status:** Owner-confirmed baseline checkpoint  
**Recorded:** 2026-12-18  
**APK build:** GitHub Actions run [#25](https://github.com/rezahosseini13731-cpu/hosseini-app/actions/runs/50164361639)  
**Source branch at build time:** `work/foundation-hardening`  
**Exact source commit:** `adc05542a5285c8c0426caa615cbf6df82127661`  
**APK artifact:** `hosseini-debug-apk` (about 74 MiB; artifact ID `17167462105`)  
**SHA-256:** `68c087f81715fa59e7fb690238ad661561780dce63fc14e399ed473021967b6e`

## Owner's checkpoint decision

The owner reviewed Build #25 and said this version is good overall, while acknowledging that some bugs remain and will be addressed later.

If the owner explicitly asks to roll back, restart, or recover from a later damaged state, use this checkpoint as the recovery starting point. Restore the source from the exact commit above; do not silently overwrite the current working branch or discard newer work. First compare the current state and preserve any useful changes. The APK artifact is a reference build and is not a substitute for the source commit.

## Owner feedback recorded for future work

1. **Main app icon:** The phone's launcher icon must use the owner's original HOSSEINI logo — the recognizable smiling 3D human head artwork (the “little head” character). Do not replace it with a generic icon or a different symbol. Current repository configuration points `flutter_launcher_icons` to `logo.png`; actual appearance on target devices still needs owner verification.
2. **Startup / launch experience:** The owner says the intended Apple-like head-logo appearance during the interval between tapping the phone icon and seeing the first Home screen was not achieved. Revisit and implement this later: show the original head logo clearly, with a polished, restrained, Apple-quality launch transition, then move promptly into Home. Preserve the recognizable original face and smile; do not add a long artificial delay.
3. These are **pending future UI tasks**, not claims that Build #25 already satisfies them.

## Verified implementation facts at checkpoint

- `pubspec.yaml` configures both Android and iOS launcher icons from `logo.png`.
- A `LaunchScreen` widget exists at `lib/app/screens/launch_screen.dart` and animates the HOSSEINI orb/head.
- However, the current `HosseiniApp` startup route uses `home: const AppShell()`; it does **not** route through `LaunchScreen`. Therefore the custom Flutter launch animation is not currently part of the active startup flow. The native OS launch/splash appearance and actual launcher icon must be checked on physical devices separately.
- Build #25 passed the repository's CI/build workflow, but this does not prove every interaction or startup appearance on physical Android/iOS devices.

## Recovery and change-control rules

- Treat commit `adc05542a5285c8c0426caa615cbf6df82127661` as the exact source baseline for this checkpoint.
- Do not merge, publish, release, or deploy merely because this checkpoint exists.
- Do not alter the protected database `hosseini_ai.db`, backend, migrations, or production credentials as part of UI recovery.
- Before any future APK build, obtain the owner's explicit approval for that build.
- Keep this checkpoint record; append later recovery records rather than rewriting the historical facts above.
