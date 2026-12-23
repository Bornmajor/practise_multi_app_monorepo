# Flutter Multi-App Monorepo: One Codebase, Many Apps

> **You are on `white-label-apps`.** One restaurant ordering app, built as a
> separate branded app for each client restaurant. The role-based project
> (customer / courier / admin apps) is on the
> [`role-based-apps`](https://github.com/Bornmajor/practise_multi_app_monorepo/tree/role-based-apps)
> branch. Overview of both: the `main` branch README.

**White-label:** the same app, rebranded for many client businesses. Each
client gets its own name, colours, features, app ID, icon and splash,
but all of them are built from **one** codebase: `apps/order_app`.

Full architecture, code organization and practice steps:
**[docs/white-label.md](docs/white-label.md)**.

## Layout

```
apps/order_app/
  clients/<id>/              WHO: client.json + logo.png per restaurant (data only)
  config/<env>.json          WHERE: dev · staging · prod
  lib/main_<env>.dart        one entry point per environment, never per client
packages/                    foundation · data · ui · shell · features (shared code)
backend/fake_backend         in-memory server for dev and tests
tools/                       dependency + client-leak checker
```

## Quick start

From the repo root, once:

```
flutter pub get
```

Run a client (from `apps/order_app`):

```
flutter run --flavor mamaPilauDev -t lib/main_dev.dart --dart-define-from-file=config/dev.json --dart-define-from-file=clients/mama_pilau/client.json
```

For the other client use `--flavor coastGrillDev` and `clients/coast_grill/client.json`.
Change **both**: the flavor sets the app ID and name, the file sets colours and
features, and nothing checks yet that they match. Plain `flutter run` starts the
built-in demo client.

Check everything (also runs in CI, [ci.yml](.github/workflows/ci.yml)):

```
dart run melos run check:deps   # layer rules + no client values in Dart code
dart run melos run analyze
dart run melos run test
```

## Add a client

Copy a folder in `apps/order_app/clients/`, rename it, change its
`client.json`, and add its flavor in `android/app/build.gradle.kts`.
Replace `logo.png` and run `dart run melos run gen:clients` for its icon and
splash. No Dart changes. See
[clients/README.md](apps/order_app/clients/README.md).

## Requirements

- Flutter 3.35+ / Dart 3.9+ (pub workspaces)
- Android SDK and/or Xcode to run the app
