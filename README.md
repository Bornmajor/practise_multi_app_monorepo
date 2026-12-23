# Flutter Multi-App Monorepo: One Codebase, Many Apps

**One Flutter codebase → many apps.** A practice monorepo for the two most
common multi-app patterns. Each one has its own branch with the details.

**New here? Start with the [summary of both approaches](docs/summary.md).**

## Role-based apps on one platform

Different apps for **different users of one business**, with different
features and one shared backend. Here: a mini delivery platform with a
customer app, a courier app and an admin app. Like Uber / Uber Driver, or
Bolt / Bolt Driver.

→ Details: branch **[`role-based-apps`](https://github.com/Bornmajor/practise_multi_app_monorepo/tree/role-based-apps)**

## White-label apps

**One app rebranded for many client businesses**: same features, each client
with its own name, logo, colours and app ID. Like ChowNow restaurant apps or
Mindbody gym apps.

→ Details: branch **[`white-label-apps`](https://github.com/Bornmajor/practise_multi_app_monorepo/tree/white-label-apps)**

## Quick start

From the repo root (covers every app and package):

```
flutter pub get
dart run melos run analyze
dart run melos run test
```

Requirements: Flutter 3.35+ / Dart 3.9+ (pub workspaces), plus the Android SDK and/or Xcode to run the apps.
