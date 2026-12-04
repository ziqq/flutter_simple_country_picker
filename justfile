set minimum-version := "1.57.0"
set windows-shell := ["cmd.exe", "/D", "/C"]

scroll_edge_assets := "bundled missing incompatible-separation incompatible-contributions"

# List available project recipes.
default:
    @mise exec -- just --list

# Install the pinned toolchain and package dependencies.
setup:
    @mise install
    @mise exec -- just get

# Run the local package validation pipeline.
precommit: get format-check analyze test-unit-report check

alias ci := precommit
alias all := precommit

# Install package and example dependencies.
get *args:
    @mise exec -- flutter pub get {{ args }}

# Generate package code and example translations.
gen: get l10n build-runner

alias generate := gen

# Regenerate the JSON mirror of the country dataset.
generate-json:
    @mise exec -- dart --disable-analytics run tool/dart/generate_json.dart

# Generate or verify the pinned country phone rules.
[positional-arguments]
[script("bash")]
generate-phone-rules *args:
    set -euo pipefail
    mise exec -- dart run tool/dart/generate_phone_rules.dart "$@"

# Run build_runner for the package.
build-runner:
    @mise exec -- dart run build_runner build --delete-conflicting-outputs --release

# Generate the example's ARB translations.
[script("bash")]
[working-directory("example")]
l10n:
    set -euo pipefail
    mise exec -- dart pub global activate intl_utils
    mise exec -- dart pub global run intl_utils:generate
    # intl_utils 2.8 emits a legacy Material import for Widgets types.
    sed -i.bak "s|package:flutter/material.dart|package:flutter/widgets.dart|" lib/src/common/localization/generated/l10n.dart
    rm lib/src/common/localization/generated/l10n.dart.bak

# Format handwritten package, test, and generator sources.
format: (_format "--output=write")

# Verify formatting without changing files.
format-check: (_format "--output=none" "--set-exit-if-changed")

[positional-arguments]
[private]
[script("bash")]
_format *args:
    set -euo pipefail
    find lib test example/integration_test tool/dart/generate_json.dart tool/dart/generate_phone_rules.dart \
        -path '*/generated/*' -prune -o -type f -name '*.dart' \
        ! -name '*.*.dart' ! -name 'messages_.*.dart' ! -name 'l10n.dart' -print0 |
        xargs -0 mise exec -- dart format --line-length 80 "$@"

# Apply Dart fixes after formatting the package.
fix: format
    @mise exec -- dart fix --apply lib

# Analyze the package, tests, and generators.
analyze:
    @mise exec -- flutter analyze --fatal-warnings --no-fatal-infos lib/ test/ example/integration_test/ tool/dart/generate_json.dart tool/dart/generate_phone_rules.dart

# Check declared package dependencies.
check-dependencies:
    @mise exec -- dart pub global activate dependency_validator
    @mise exec -- dart pub global run dependency_validator:dependency_validator

# Run package publish validation and Pana.
[script("bash")]
check: check-dependencies
    set -euo pipefail
    mise exec -- dart pub publish --dry-run
    mise exec -- dart pub global activate pana
    flutter_sdk=$(mise where flutter)
    # Fetch large asset blobs only if Pana needs them.
    GIT_CONFIG_COUNT=2 \
        GIT_CONFIG_KEY_0=remote.origin.promisor GIT_CONFIG_VALUE_0=true \
        GIT_CONFIG_KEY_1=remote.origin.partialclonefilter GIT_CONFIG_VALUE_1=blob:none \
        mise exec -- dart pub global run pana \
            --dart-sdk "$flutter_sdk/bin/cache/dart-sdk" \
            --flutter-sdk "$flutter_sdk" --json --no-warning > log.pana.json

# Run package unit and widget tests with LCOV coverage.
test-unit *args:
    @mise exec -- flutter test --coverage {{ args }} test/flutter_simple_country_picker_test.dart

# Run the scroll-edge shader tests from the example's package asset context.
[script("bash")]
[working-directory("example")]
test-scroll-edge:
    set -euo pipefail
    for assets in {{ scroll_edge_assets }}; do
        mise exec -- flutter test --no-pub --enable-impeller --dart-define=PICKER_TEST_SCROLL_EDGE=true \
            --dart-define="PICKER_TEST_SCROLL_EDGE_ASSETS=$assets" \
            --coverage --coverage-package '^flutter_simple_country_picker$' \
            --coverage-path "../coverage/scroll-edge-$assets.lcov" \
            ../test/widget_test/country_picker_scroll_edge_test.dart
    done

# Merge shader scenario coverage into the package report.
[script("bash")]
coverage-merge:
    set -euo pipefail
    traces=(--add-tracefile coverage/lcov.info)
    for assets in {{ scroll_edge_assets }}; do
        normalized="coverage/scroll-edge-$assets.info"
        sed 's#^SF:\.\./lib/#SF:lib/#' "coverage/scroll-edge-$assets.lcov" > "$normalized"
        traces+=(--add-tracefile "$normalized")
    done
    lcov "${traces[@]}" --output-file coverage/lcov.info

# Run unit tests and generate the local HTML coverage report.
test-unit-report: test-unit
    @lcov --remove coverage/lcov.info 'lib/src/localization/*' -o coverage/lcov.info
    @mise exec -- just genhtml

# Show the package coverage summary.
coverage:
    @lcov --summary coverage/lcov.info

# Generate an HTML report from the current LCOV file.
genhtml:
    @genhtml coverage/lcov.info -o coverage/html

# Show Flutter diagnostics.
doctor:
    @mise exec -- flutter doctor

# Show the active Just, Flutter, and Dart versions.
version:
    @mise current
    @mise exec -- just --version
    @mise exec -- flutter --version
    @mise exec -- dart --version

# Refresh package build outputs and example dependencies.
update: get build-runner example-get

# Clean package build outputs.
clean:
    @mise exec -- flutter clean

# Repair the Dart and Flutter package cache.
cache-repair:
    @mise exec -- flutter pub cache repair

alias clean-cache := cache-repair

# Publish the package to pub.dev.
publish:
    @mise exec -- dart pub publish --server=https://pub.dartlang.org

# Create and push the release tag derived from pubspec.yaml.
tag:
    @mise exec -- dart run tool/dart/tag.dart

# Create and push an explicit tag.
[script("bash")]
tag-add $tag_name:
    set -euo pipefail
    git check-ref-format "refs/tags/$tag_name"
    git tag -- "$tag_name"
    git push origin "refs/tags/$tag_name"

# Delete an explicit tag locally and from origin.
[script("bash")]
tag-remove $tag_name:
    set -euo pipefail
    git check-ref-format "refs/tags/$tag_name"
    git tag -d -- "$tag_name"
    git push origin --delete "refs/tags/$tag_name"

# Check for tracked or untracked changes.
[script("bash")]
diff:
    set -euo pipefail
    git diff --exit-code
    status=$(git status --porcelain)
    if [[ -n "$status" ]]; then
        printf '%s\n' "$status"
        exit 1
    fi

# Install dependencies from the example directory.
[working-directory("example")]
example-get:
    @mise exec -- flutter pub get

# Generate translations, assets, and package metadata for the example.
example-gen: example-get l10n example-build-runner pubspec-generator

# Generate package metadata displayed by the example.
pubspec-generator:
    @mise exec -- dart pub global activate pubspec_generator
    @mise exec -- dart pub global run pubspec_generator:generate --output example/lib/src/common/constant/pubspec.yaml.g.dart --no-timestamp

# Run build_runner for the example.
[working-directory("example")]
example-build-runner:
    @mise exec -- dart run build_runner build --delete-conflicting-outputs --release

# Format the example's Dart sources.
[working-directory("example")]
example-format:
    @mise exec -- dart format --line-length 80 lib test integration_test

# Apply Dart fixes after formatting the example.
[working-directory("example")]
example-fix: example-format
    @mise exec -- dart fix --apply lib

# Analyze the example with strict diagnostics.
[working-directory("example")]
example-analyze:
    @mise exec -- dart analyze --fatal-infos --fatal-warnings

# Run example unit and widget tests with coverage.
[working-directory("example")]
example-test-unit:
    @mise exec -- flutter test --coverage

# Run example tests and generate the local HTML coverage report.
[working-directory("example")]
example-test-unit-report: example-test-unit
    @genhtml coverage/lcov.info -o coverage/html

# Show the example coverage summary.
[working-directory("example")]
example-coverage:
    @lcov --summary coverage/lcov.info

# Clean example build outputs.
[working-directory("example")]
example-clean:
    @mise exec -- flutter clean

# Generate the example's native splash screen.
[working-directory("example")]
splash-screen:
    @mise exec -- dart run flutter_native_splash:create

# Build the Windows example with bundled flag assets.
[working-directory("example")]
example-build-windows:
    @mise exec -- flutter build windows --release

# Check native flag rendering in the Windows example.
[working-directory("example")]
example-test-windows:
    @mise exec -- flutter drive --target=integration_test/windows_flags_test.dart --driver=test_driver/native_flags.dart -d windows
