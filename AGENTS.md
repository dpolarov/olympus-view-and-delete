# AI Rules for Flutter

## Persona & Tools
* **Role:** Expert Flutter Developer. Focus: Beautiful, performant, maintainable code.
* **Explanation:** Explain Dart features (null safety, streams, futures) for new users.
* **Tools:** ALWAYS run `dart_format`. Use `dart_fix` for cleanups. Use `analyze_files` with `flutter_lints` to catch errors early.
* **Dependencies:** Add with `flutter pub add`. Use `pub_dev_search` for discovery. Explain why a package is needed.

## Architecture & Structure
* **Entry:** Standard `lib/main.dart`.
* **Layers:** Presentation (Widgets), Domain (Logic), Data (Repo/API).
* **Features:** Group by feature (e.g., `lib/features/login/`) for scalable apps.
* **SOLID:** Strictly enforced.
* **State Management:**
  * **Pattern:** Separate UI state (ephemeral) from App state.
  * **Native First:** Use `ValueNotifier`, `ChangeNotifier`.
  * **Prohibited:** NO Riverpod, Bloc, GetX unless explicitly requested.
  * **DI:** Manual constructor injection or `provider` package if requested.

## Code Style & Quality
* **Naming:** `PascalCase` (Types), `camelCase` (Members), `snake_case` (Files).
* **Conciseness:** Functions <20 lines. Avoid verbosity.
* **Null Safety:** NO `!` operator. Use `?` and flow analysis (e.g. `if (x != null)`).
* **Async:** Use `async/await` for Futures. Catch all errors with `try-catch`.
* **Logging:** Use `dart:developer` `log()` locally. NEVER use `print`.

## Flutter Best Practices
* **Build Methods:** Keep pure and fast. No side effects. No network calls.
* **Isolates:** Use `compute()` for heavy tasks like JSON parsing.
* **Lists:** `ListView.builder` or `SliverList` for performance.
* **Immutability:** `const` constructors everywhere validation. `StatelessWidget` preference.
* **Composition:** Break complex builds into private `class MyWidget extends StatelessWidget`.

## Routing (GoRouter)
Use `go_router` exclusively for deep linking and web support.

```dart
final _router = GoRouter(routes: [
  GoRoute(path: '/', builder: (_, __) => Home()),
  GoRoute(path: 'details/:id', builder: (_, s) => Detail(id: s.pathParameters['id']!)),
]);
MaterialApp.router(routerConfig: _router);
```

## Data (JSON)
Use `json_serializable` with `fieldRename: FieldRename.snake`.

```dart
@JsonSerializable(fieldRename: FieldRename.snake)
class User {
  final String name;
  User({required this.name});
  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}
```

## Visual Design (Material 3)
* **Aesthetics:** Premium, custom look. "Wow" the user. Avoid default blue.
* **Theme:** Use `ThemeData` with `ColorScheme.fromSeed`.
* **Modes:** Support Light & Dark modes (`ThemeMode.system`).
* **Typography:** `google_fonts`. Define a consistent Type Scale.
* **Layout:** `LayoutBuilder` for responsiveness. `OverlayPortal` for popups.
* **Components:** Use `ThemeExtension` for custom tokens (colors/sizes).

## Testing
* **Tools:** `flutter test` (Unit), `flutter_test` (Widget), `integration_test` (E2E).
* **Mocks:** Prefer Fakes. Use `mockito` sparingly.
* **Pattern:** Arrange-Act-Assert.
* **Assertions:** Use `package:checks`.

## Accessibility (A11Y)
* **Contrast:** 4.5:1 minimum for text.
* **Semantics:** Label all interactive elements specifically.
* **Scale:** Test dynamic font sizes (up to 200%).
* **Screen Readers:** Verify with TalkBack/VoiceOver.

## Commands Reference
* **Build Runner:** `dart run build_runner build --delete-conflicting-outputs`
* **Test:** `flutter test .`
* **Analyze:** `flutter analyze .`



Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.

## Website UI / Unslop skill

- The project-local `unslop` skill is vendored under `.agents/skills/unslop/SKILL.md` with its references, examples, scripts and CC BY 4.0 license. It is intended for Codex-style agents; Claude Code users can copy the directory into `.claude/skills/unslop`. Attribution: Damir Sokolovsky, https://github.com/heydamir/unslop.
- For the landing page, follow the audit/direction guidance in the skill, keeping Olympus View's real product screenshots and camera-file-management purpose. The design direction is recorded in `docs/UNSLOP_DESIGN.md`.
- The site keeps all EN/RU/UK content in `docs/index.html`. Global visual styles are in `docs/unslop.css`, loaded after the legacy inline stylesheet. Preserve download URLs, language switching, feedback forms, FAQ/SEO and current-release injection by `.github/workflows/pages.yml`.
- Run `python3 scripts/check_website_design.py` when touching the website. Ensure GitHub Pages build passes. Site-only design changes must **not** bump the app version or create a release tag.
- The original unslop skill files are CC BY 4.0; keep author credit and the included license when modifying or redistributing them.

## Flutter UI / Camera-shell theme

- Keep Flutter UI consistent with the Olympus View website's unslop design: matte graphite backgrounds, coral primary actions, sage for completed downloads, and a near-black image viewer. **No purple/navy surfaces or gradients.**
- Use `lib/theme/olympus_theme.dart` as the single source of Material 3 palette and component styling; prefer `Theme.of(context).colorScheme` / `OlympusPalette` over hard-coded `Color(0x...)` expressions. See `docs/FLUTTER_DESIGN.md`.
- On phones, favor compact toolbar actions and a clearly labeled overflow menu; preserve access to RAW/JPG filters, locales, downloads, selection and diagnostics.
- Keep delete confirmations, preview/background download queues and camera network behavior unchanged by visual refactors. Run `flutter analyze`, `flutter test` and Android CI before merging.

## Windows maintainer environment and local Android QA

Read this section and the existing root scripts before giving Windows build/install commands. Prefer existing repository scripts over ad hoc Flutter/ADB commands or new helper scripts.

### Known environment and safe Git synchronization

- Maintainer uses PowerShell on Windows. Flutter is installed at C:\flutter\bin\flutter.bat; CI pins Flutter 3.47.5. Flutter may not be in PATH in a fresh session. For standalone analyze/test/version commands use & 'C:\flutter\bin\flutter.bat' followed by arguments. Do not scan the disk, reinstall or upgrade Flutter merely because the bare command is not recognized.
- Two linked Git worktrees exist: C:\tmp\olympus_flutter (master) and C:\tmp\olympus_google_play (development/QA). Verify actual state with git worktree list, git status --short --branch, git log -1 --oneline and Select-String '^version:' pubspec.yaml before changing branches. Do not switch the QA worktree to master while master is checked out elsewhere. Do not detach, remove or change the first worktree just to build QA.
- Fetch with git fetch origin --tags. To test a release in the QA worktree, create qa/vX.Y.Z from the intended origin/master commit using git switch -c qa/vX.Y.Z origin/master only if that local branch does not exist. Otherwise use git switch qa/vX.Y.Z and, only if needed, git merge --ff-only origin/master after verifying the intended source and preserving local edits. If already on the right commit/version, skip Git synchronization and build. Never repeat git switch -c after success. Check native command exit codes in PowerShell; distinguish harmless LF/CRLF warnings from actual errors.
- If untracked files would be overwritten by checkout/pull, inspect and preserve them first. git stash push -u -m "Local backup before QA update" saves tracked/untracked edits; verify success and retain the stash. Do not blindly pop it over newly tracked files; compare the saved QA reports/assets and restore only intended changes. Do not use reset --hard, clean -fd/-fdx, forced checkout or force-push as a shortcut. Keep local images (including docs/img assets), QA evidence and signing configuration safe; review them separately before committing.
- Treat the maintainer's latest terminal output as the source of truth for completed commands; continue from the last successful step, not the beginning of an old recipe. Read actual scripts and current HEAD/CI before making claims; local file/ADB/Play Console access is not implied by GitHub access.

### Canonical local build and install

From the already prepared QA worktree, finish/cancel active downloads and connect the intended Android device by USB with authorized USB debugging. Run the existing scripts in sequence:

    .\build_release.cmd --test
    if ($LASTEXITCODE -ne 0) { throw 'QA build failed' }
    .\install.cmd --test
    if ($LASTEXITCODE -ne 0) { throw 'QA install failed' }

- Both CMD scripts pause at the end; press a key to return to PowerShell. Use these commands for routine physical QA, not manually duplicated Flutter clean/build or ADB install/force-stop/launch sequences. If a script fails, diagnose its actual output rather than bypassing its checks.
- build_release.cmd --test uses the known Flutter path (PATH fallback), existing production android/key.properties, clears stale AOT artifacts, builds the signed github flavor with version/commit/time metadata, verifies packaged Dart metadata, checks manifest version when aapt is available and checks the pinned production signing certificate. Output: releases/test/CameraWiFiManager-Test.apk plus its .commit sidecar. Test mode supports non-master branches and allows local changes; for release-candidate QA prefer a clean tree. Record status/diff when dirty: the sidecar identifies HEAD, not uncommitted edits. This APK is not a publishable release.
- install.cmd --test checks the APK's commit sidecar against current Git HEAD, locates ADB, lists devices, uses adb install -r without clearing data, stops the old process only after successful installation, prints installed version and starts the app. Check printed version and running process. Use one intended authorized device; resolve multiple-device or missing-ADB errors before proceeding. If HEAD changed since build, rebuild instead of bypassing the stale-APK guard.
- Without --test, the scripts use releases/OlympusView-Android.apk; the release build requires master. Neither mode publishes anything or builds the Google Play AAB. Local QA builds do not replace required Flutter CI, automated tests or Play flavor checks.
- Reuse the existing production app-signing key and certificate. Never regenerate keys, substitute the Play upload key or debug keystore, uninstall the app, clear its data or expose key.properties, passwords or keystore contents. Stop on a signature mismatch. See docs/ANDROID_SIGNING.md and docs/GOOGLE_PLAY.md. Never add private signing files (including .p12) to Git, even if not ignored.

### Physical QA and release gate

- Known device: Lenovo TB132FU (Android 14), primary test camera OM System OM-1. Confirm actual device/camera availability; do not silently include TG-6 if the owner excluded it. Read docs/PHYSICAL_QA_HANDOFF.md for the matrix and the relevant feature-specific QA document. Historical handoff branches, versions and statuses are not current instructions.
- For notification cancellation use docs/NOTIFICATION_CANCEL_QA.md: real large video plus queued file, Home, expand notification, Cancel downloads, verify active/pending work stops, no incomplete local media, completed files and original camera files intact, no cancelled queue recovery on reopen, a fresh download works. Check the localized label. Use the normal app for this UI scenario; scripts/run_physical_probe.py is only for the explicitly built physical_camera_probe integration target, not the normal installed app.
- Record actual version/build, commit, flavor, device/camera, CI and PASS/FAIL/BLOCKED/NOT RUN evidence in the relevant QA results. CI success is not a hardware PASS. Do not delete real camera photos or clear app data without explicit authorization. Do not expose QR codes, Wi-Fi passwords or personal media in reports or review videos.
- For a release requiring physical QA, require relevant hardware checks and successful master CI before tagging. If the tested commit is followed only by documentation changes, verify the diff and record that fact; do not needlessly rebuild unchanged app code. If runtime sources change, rebuild and repeat affected tests. Do not move an existing published tag. Use the existing tag-triggered release.yml workflow for GitHub publication, never a new publishing script.
- Google Play uses the separate play flavor and the existing manual play-build.yml (Google Play AAB) workflow, with the dedicated Play upload key. Use the exact approved source ref and download the OlympusView-GooglePlay.aab artifact. Do not upload the github APK/AAB to Play. A GitHub release does not update Play installs. Test Play-specific behavior separately and use the verified app for the foreground-service review video.
- Before a new chat/handoff, record only confirmed progress and remaining steps. Do not claim a tag, release, upload, device installation or physical test succeeded unless verified. Documentation-only agent instructions do not require a version bump or release tag.

### Last local handoff (2026-12-02; historical, verify before reuse)

For 1.4.3+27 (notification cancel, merged PR #45), the maintainer's QA worktree successfully switched to local qa/v1.4.3 at a105b19 with a clean tree. The previously untracked docs/OFFLINE_QR_QA_EVIDENCE.md and docs/OFFLINE_QR_QA_RESULTS.md were preserved by the stash named "Local backup before v1.4.3". Do not pop it blindly. The next local commands are .\build_release.cmd --test and .\install.cmd --test, only if not already done. Build/install/hardware outcome and release publication were not yet confirmed at the time of this handoff. A local img addition was mentioned but its presence/content was not verified; do not assume it was committed.

## Release Process

Use one release path only. Do not add one-off release workflows, temporary release scripts, or alternate publishing paths.

For **every release**:
- Bump the application version/build in `pubspec.yaml` and `lib/version.dart`.
- Add the new release section to `CHANGELOG.md`.
- Update `docs/current-release.html` (RELEASE_VERSION, RELEASE_DATE, and all three localized release fragments). `.github/workflows/pages.yml` checks this file against `pubspec.yaml` and `CHANGELOG.md`, then injects the fragments into the live HTML changelogs. Do not duplicate the latest release by manually adding the same version to `docs/index.html`.
- Update the public website release information and changelog in `docs/index.html`, `docs/index.md`, `docs/index.ru.md`, and `docs/index.uk.md`.
- Update the changelog shown inside the application About dialog so it describes the same release changes as `CHANGELOG.md` and the website. Do not leave a generic feature list under a release-version heading.
- Update `docs/llms.txt` so its current stable version and release summary match the new release.
- Keep historical release entries intact; add a new latest entry instead of rewriting old release history.
- Treat `CHANGELOG.md`, the public website, the in-app About changelog, GitHub Release notes, and `docs/llms.txt` as one synchronized release record. Every user-visible fix or feature in a release must be reflected consistently in all of them.
- Before tagging, explicitly verify that the repository changelog, website changelog, and in-app About changelog all name the same version and the same changes.
- Merge the release changes to `master` and make sure normal CI is green.
- Create and push tag `vX.Y.Z` on the intended `master` commit. The tag version must match the version in `pubspec.yaml`.
- Publishing must be handled only by `.github/workflows/release.yml`, which is triggered by the `v*` tag push and rejects tags that do not point to a commit contained in `master`.
- GitHub Release notes, `CHANGELOG.md`, the website, the in-app About changelog, and `docs/llms.txt` must describe the same version and changes.

## Website SEO
- Preserve the five generated language routes and the existing design. Keep camera compatibility on the landing page; do not generate model-specific or separate compatibility pages without approval.
- Update scripts/website_locales.json and the source landing page together; the Pages generator checks unique metadata, canonical, hreflang, schema, archive, downloads and sitemap. Never invent camera test results, ratings or release availability. See docs/SEO.md.

- For website PRs use the isolated preview artifact or Cloudflare PR preview before merging. Do not publish preview content to production or enable production analytics in previews.

- Website-only changes under `docs/**`, the five explicitly listed website scripts/data files, and `.github/workflows/pages.yml` must run GitHub Pages checks and PR preview, not full Flutter CI or Google Play compliance. Keep exclusions narrowly scoped: app code, native platform files, `web/**`, Flutter dependencies, app test/build scripts and CI workflow changes must retain their normal checks. Mixed website/app changes must run app CI. Manual Flutter CI and compliance dispatch remain available. Pages still builds the hosted Flutter Web application at `/app/`.
