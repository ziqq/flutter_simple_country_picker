# AGENTS.md

## Cursor Cloud specific instructions

### What this repo is

Flutter/Dart repository for the **flutter_simple_country_picker** package and its example app. The package provides:

- a country picker bottom sheet
- a phone input with country selection and mask formatting
- bundled country metadata and localizations

Treat this repository as a **published package**, not an app-first codebase.

### Public API boundaries

- Everything under `lib/` is part of the package surface and must be treated as potentially public API.
- Prefer additive, backward-compatible changes.
- Avoid renaming or removing public symbols unless the change is intentionally breaking and documented.
- If a symbol is intended to stay internal, keep it out of the root export in `lib/flutter_simple_country_picker.dart`.

### Repository layout

- `lib/flutter_simple_country_picker.dart`: root package export surface
- `lib/src/model/`: core public model types such as `Country`
- `lib/src/widget/`: picker and input widgets
- `lib/src/controller/`: state and phone parsing/resolution logic
- `lib/src/constant/country_codes.dart`: bundled source-of-truth dataset
- `lib/src/constant/country_codes.g.json`: generated JSON mirror of the dataset
- `lib/src/localization/`: localization delegate and translations
- `example/`: example application that is published with sources but not platform/build artifacts
- `tool/dart/generate_json.dart`: regenerates the JSON mirror from the Dart dataset

### Toolchain (pre-installed on the VM snapshot)

- **Flutter and Just**: managed via [mise](https://mise.jdx.dev/) and pinned in `mise.toml` and `mise.lock`. Run `mise install` after cloning or when `mise.toml` changes. CI installs the same versions with `jdx/mise-action`.
- **Android SDK**: `$HOME/Android/Sdk` with latest platforms, build-tools, emulator, and an x86_64 system image. Set `ANDROID_HOME` and point Flutter at it with `flutter config --android-sdk "$ANDROID_HOME"`.
- **JDK 21**: OpenJDK 21 (`JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64`).

### Bootstrap (after `git pull`)

From repo root:

```bash
mise install
mise exec -- just get
```

The VM update script runs the dependency refresh steps above automatically.

### Common commands

| Task | Command |
|------|---------|
| Full local validation | `mise exec -- just precommit` |
| Unit and widget tests | `mise exec -- just test-unit` |
| Analyze package | `mise exec -- just analyze` |
| Check formatting | `mise exec -- just format-check` |
| Format code | `mise exec -- just format` |
| Regenerate JSON mirror | `mise exec -- just generate-json` |
| Dry-run publish checks | `mise exec -- just check` |
| Get dependencies | `mise exec -- just get` |

Both Makefiles delegate to the same recipes for compatibility.

### Testing expectations

- Prefer focused test runs first, then use `mise exec -- just test-unit` when validating the full package test suite.
- Keep tests grouped semantically by the method, getter, or behavior under test.
- Prefer minimal unit coverage additions over production changes when the goal is to raise coverage without changing behavior.
- When changing widget behavior, ensure both unit-level and widget-level expectations still hold.

### Country dataset rules

- `lib/src/constant/country_codes.dart` is the authoritative bundled dataset.
- `lib/src/constant/country_codes.g.json` must stay in sync with the Dart dataset.
- After editing the Dart dataset, run:

```bash
mise exec -- just generate-json
```

- Do not replace the bundled phone-oriented dataset with a generic country metadata source unless the phone parsing and formatting behavior remains intact.
- Be careful with shared calling codes and alias normalization. Small data edits can change phone resolution behavior.

### Localization rules

- Built-in localizations are part of the product value. Keep `CountryLocalizations`, translations, README examples, and tests aligned.
- If you add or rename locale-facing API, validate both unit and widget localization tests.
- Avoid introducing unresolved dartdoc references in localization or widget docs.

### Example and publishing rules

- The repository publishes package sources plus the example source code.
- Do not publish build artifacts, generated coverage output, or rendered docs.
- `.pubignore` intentionally excludes `coverage/`, `build/`, `reports/`, and `doc/api/`, while keeping example source files.
- If you add large example assets or generated files, confirm they are intended to ship in the package archive.

### Source cleanup and local artifacts

- Use `theme` for `Theme.of(context)` and `pickerTheme` for `CountryPickerTheme.resolve(context)`. Declare them in that
  order when both are needed.
- Use `defaultTargetPlatform` for platform checks. Avoid `theme.platform`, which can be overridden by the theme.
- Write simple expressions directly in widgets. Avoid helpers that only wrap those expressions.
- Sort `analysis_options.yaml` alphabetically within each existing group. Keep comments with their rules and preserve lint
  values, diagnostic severities, and exclusions. Put changes to analyzer behavior in a separate commit.
- Keep raw traces, diagnostic screenshots, and prototype source outside the checkout or in a local `reports/` directory
  excluded by both Git and Dart analysis. Record the result, reproduction method, and artifact link in the PR.
- If a file contains local user edits, stage only the hunks for the current task. Verify the exact diff being committed.

### Release checklist

- Update `CHANGELOG.md` for user-visible package changes.
- Keep README examples aligned with the actual exported API.
- Run `mise exec -- just precommit` before declaring release readiness.
- Treat `dart analyze` issues and `pub publish --dry-run` failures as release blockers.
- Informational messages about newer incompatible dependency versions are not blockers by themselves.

### Notes for agents

- Run shared commands through `mise exec -- just`. For focused commands, run Flutter and Dart through mise (`mise exec -- flutter ...`, `mise exec -- dart ...`) to match the SDK used by CI.
- If coverage drops after an API addition, first add focused tests before changing implementation.
- When a user asks whether the package is release-ready, rely on the latest `mise exec -- just precommit` result rather than editor diagnostics alone.
