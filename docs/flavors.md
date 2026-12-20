# Environments: dev, staging, prod

**Implemented for `customer_app` only**, as the example. `courier_app` and
`admin_app` still run against the fake backend with a single entry point. Copy
the steps below when they need environments.

## What each environment is

| | dev | staging | prod |
|---|---|---|---|
| Backend | In-memory `FakeBackend` | Real server (`HttpTransport`) | Real server (`HttpTransport`) |
| Practice account pre-filled | Yes | No | No |
| Corner banner | `DEV` | `STAGING` | none |
| Android app ID | `com.practise.customer_app.dev` | `com.practise.customer_app.stg` | `com.practise.customer_app` |
| App name on the phone | Customer DEV | Customer STG | Customer |

All three can be installed side by side. The staging and prod URLs in
`config/` are placeholders (`example.com`); there is no real server yet (Phase 7),
so those builds show "Could not reach the server" on sign-in.

## The pieces

```
apps/customer_app/
├── config/
│   ├── dev.json         {"ENV_NAME": "dev", "API_BASE_URL": ""}
│   ├── staging.json     public values only: anything in an app can be extracted
│   └── prod.json
├── lib/
│   ├── main.dart        plain `flutter run` → same as main_dev.dart
│   ├── main_dev.dart    FakeBackend + DevLogin  ← the ONLY file importing fake_backend
│   ├── main_staging.dart HttpTransport(env.apiBaseUrl)
│   └── main_prod.dart   HttpTransport(env.apiBaseUrl)
├── android/app/build.gradle.kts   productFlavors: dev, staging, prod
└── pubspec.yaml         default-flavor: dev
```

How a value travels:
`config/prod.json` → `--dart-define-from-file` → `AppEnvironment.fromDefines()`
(in `core`) → `main_prod.dart` picks the transport → `CustomerApp(environment: …)`
→ `AppShell` shows the banner (not in prod).

**Why one entry point per environment?** The compiler only includes code
reachable from the entry point (`-t`). Because only `main_dev.dart` imports
`fake_backend`, prod builds contain no fake server and no test accounts.

## Commands

Run from `apps/customer_app`:

```
flutter run --flavor dev     -t lib/main_dev.dart     --dart-define-from-file=config/dev.json
flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=config/staging.json
flutter run --flavor prod    -t lib/main_prod.dart    --dart-define-from-file=config/prod.json

flutter build apk --release --flavor prod -t lib/main_prod.dart --dart-define-from-file=config/prod.json
```

Plain `flutter run` still works on Android: `default-flavor: dev` and
`lib/main.dart` both point at dev. Always pass `-t` for staging and prod:
`lib/main.dart` imports the dev setup.

## iOS (not done yet: needs a Mac)

Android flavors are done in Gradle. iOS needs the same in Xcode:

1. In Xcode, duplicate the `Debug`, `Release` and `Profile` build configurations
   per flavor: `Debug-dev`, `Release-dev`, `Debug-staging`, …, `Release-prod`.
2. Create schemes named exactly `dev`, `staging`, `prod`, each using its configurations.
3. Per configuration, set `PRODUCT_BUNDLE_IDENTIFIER`
   (`com.practise.customerApp.dev`, …) and a display name (`Customer DEV`, …),
   ideally through one `.xcconfig` file per flavor.

Until then, iOS builds of `customer_app` need those schemes, because
`default-flavor: dev` asks for a `dev` scheme.

## Adding environments to another app

1. Copy `config/*.json` and `lib/main_dev.dart`, `main_staging.dart`, `main_prod.dart`; change the app class and dev account.
2. Make `lib/main.dart` call `main_dev.dart`.
3. Add the `buildFeatures { resValues = true }` and `productFlavors` blocks to `android/app/build.gradle.kts`, set `android:label="@string/app_name"`, and add the INTERNET permission to `src/main/AndroidManifest.xml`.
4. Add `default-flavor: dev` under `flutter:` in the app's pubspec.
5. Do the iOS steps above.
6. Check: build the prod APK and search it for `FakeBackend` and the seed emails. Expect no hits.

## Verified (customer_app, release APKs, arm64)

| Searched for | prod build | dev build |
|---|:-:|:-:|
| `FakeBackend` | not found | found |
| Practice email `juma@customer.test` | not found | found |
| Practice password | not found | found |
| `HttpTransport`, `CatalogScreen`, `AppShell` (control: should be there) | found | (HttpTransport not imported in dev) |
| App ID (`aapt dump badging`) | `com.practise.customer_app` | `com.practise.customer_app.dev` |
| App name | Customer | Customer DEV |

Plain `flutter build apk --debug` (no `--flavor`) builds `devDebug`, thanks to
`default-flavor: dev`.

How to repeat the check: unzip the APK and search
`lib/arm64-v8a/libapp.so` for the strings (e.g. `grep -a -c FakeBackend libapp.so`).

**Gradle note:** `resValue(...)` in a flavor needs
`buildFeatures { resValues = true }` with current Android Gradle Plugin versions,
otherwise the build fails with "contains custom resource values, but the feature is disabled".
