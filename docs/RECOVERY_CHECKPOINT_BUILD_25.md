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


## Owner UI feedback and implementation record — 2026-12-19

The owner supplied a Home-screen screenshot and requested a more restrained, minimal visual hierarchy. These changes apply to the working branch after Build #25; they do not alter the historical Build #25 checkpoint or its recovery commit.

### Approved visual changes
1. Daily motivational quote: reduce the type size and weight, make it compact and refined, remove the dark rectangular/boxed background appearance, and keep only a very subtle shadow directly on the text.
2. Typography: move the shared section-heading style toward a lighter, more minimal weight and slightly smaller scale. Avoid heavy/bold display treatment where not needed.
3. Bottom navigation: remove the Follow-ups/calendar destination icon from the floating capsule. Follow-ups remains a real page and must remain reachable through the dashboard calendar entry point and its existing workflows; it is not deleted.
4. Bottom navigation height: reduce the dock and its containing bottom row from 78 logical pixels to 64 logical pixels (about 18% shorter). Preserve the assistant entry point, centered Create action, remaining Home/Files/Customers destinations, touch accessibility, and capsule appearance.
5. Home dashboard: remove the entire «پیگیری‌های مهم» heading and its card/widget from the normal dashboard. Leave the space visually unfilled rather than replacing it with another section.
6. Home dashboard: remove the entire «مشتریان نیازمند توجه» heading and its card/widget from the normal dashboard. Leave the space visually unfilled rather than replacing it with another section.

### Daily quote rotation — owner-provided trial set
Display one quote per Tehran business day, rotating through this six-item trial set. The attributions below are the character attributions supplied by the owner; they are not independently verified source citations.

**ارن**
- «اگه برنده بشی زنده می‌مونی، اگه ببازی می‌میری، اگه مبارزه نکنی نمی‌تونی ببری!»
- «من وقت این رو ندارم که نگران درستی و نادرستی باشم، یه داستان ترسناک هیچوقت پایان خوشحال کننده‌ای نخواهد داشت!»

**آرمین**
- «برای پیشی گرفتن از هیولاها، باید حاضر باشید تا انسانیت خودتون رو دور بندازید!»
- «آدم‌هایی که توان دور انداختن چیزهای با ارزش رو ندارن، هیچوقت نمی‌تونن امیدوار باشن که چیزی را تغییر بدن!»

**میکاسا**
- «فقط افراد پیروز حق زندگی کردن دارن! این دنیا به همین اندازه ظالمه!»
- «درسته این دنیا بی‌رحمه، اما درعین‌حال خیلی زیباست!»

This is an experimental daily set. Keep the quotes as supplied; do not silently rewrite them or add more without owner approval. Rotation uses the Tehran/Jalali day and should remain stable during that day, including after app restarts.

### Implementation commits
- Dashboard quote typography, quote set, and removal of the two Home sections: `162b5d574cfc4fae1f8061c94b76209e96f90675`
- Remove Follow-ups icon from the dock and reduce dock height: `9640e13ca7159ee1e08ec4e63bcdfda40386de03`
- Reduce the containing bottom navigation row height: `d9320349d8bf333890b7f8698a6da2c47c478089`
- Refine shared section-heading typography: `f47eba73825d8df18555299d93dd9d8d35db321d`
- Update dock regression test: `b0f558f6c4cc7973e24a89647ac31195151cb864`
- Make dashboard calendar entry tappable and normalize saved quote index after changing the rotation set: `4d089a62b9c6cd6cb7f5dae6e8acb11aa76912df`

### Verification boundary
These are source changes on `work/foundation-hardening`. They are not yet a new APK and have not yet been confirmed on a physical device. Run CI/regression tests before treating the code changes as verified. Do not overwrite or modify the Build #25 recovery baseline.
