# Contributing to U-Fit

Thank you for your interest in contributing to **U-Fit**!

## Before You Start

Please read these two short guides so your changes fit the codebase conventions:
- [`RULES.md`](RULES.md) — Coding standards, do/don't examples, and lint ratchets.
- [`FOLDER_STRUCTURE.md`](FOLDER_STRUCTURE.md) — Feature layering (`domain` / `data` / `presentation`) and where files belong.

## Development Setup

1. Install Flutter `3.44.1` (pinned in `.fvmrc`) and optionally `rps`:
   ```bash
   dart pub global activate rps
   ```
2. Install dependencies, create your local `env/dev.json`, and generate code:
   ```bash
   fvm flutter pub get
   cp env/dev.example.json env/dev.json
   rps firebase:init
   rps gen
   ```
   Generated files (`*.g.dart`, `*.freezed.dart`, `*.gr.dart`, `*.config.dart`, `locale_keys.g.dart`) are git-ignored. Re-run `rps gen` (or `rps gen:changed`) after editing models, routes, injectable classes, or translations.

## Verification Checklist

Run the full local verification suite before pushing:

```bash
rps check        # comment/rule lints, codegen, format check, flutter analyze, flutter test
rps analyze      # flutter analyze + dart run custom_lint
```

If you prefer running commands directly:
```bash
dart run tool/comment_lint.dart
dart run tool/rule_lint.dart
dart format --output=none --set-exit-if-changed lib test
flutter analyze
dart run custom_lint
flutter test
```

## Secret Hygiene

**Never commit secrets or personal build artifacts.** Specifically, do not commit:
- `env/*.json` (only `env/*.example.json` templates are tracked)
- Android keystores (`*.jks`, `*.keystore`) or `android/key.properties`
- Personal Apple Team IDs, provisioning profiles, or signing certificates
- Google OAuth client secrets or live Firebase config files

Run `gitleaks detect --config .gitleaks.toml` locally if you have `gitleaks` installed. See [`SECURITY.md`](SECURITY.md) for more details.

## Pull Request Workflow

1. Fork the repository and create a focused branch from `main` (e.g., `fix/ble-reconnect` or `feat/alarm-sync`).
2. Keep PRs small and scoped to one concern; add or update unit/BLoC tests for behavioral changes.
3. Ensure `rps check` and `dart run custom_lint` pass with zero errors or warnings.
4. Open a Pull Request using the PR template and describe what changed, why, and how you tested it (including the watch model and OS version if hardware-related).

By submitting a contribution, you agree that it will be licensed under the [Apache License 2.0](LICENSE).
