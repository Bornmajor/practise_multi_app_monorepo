# practise_multi_app_monorepo

A practice project: **one Flutter codebase that builds three separate apps**
(customer, courier, admin) for a mini delivery platform. Each app ships only
the code it needs and has its own colours.

Full details: **[docs/architecture.md](docs/architecture.md)**
(code organization, dependency rules, design system, backend and test accounts,
Melos, keeping apps separate, references).
Build order and status: **[docs/roadmap.md](docs/roadmap.md)**.

## Layout

```
apps/        customer_app · courier_app · admin_app       (thin shells)
packages/    foundation/ · data/ · ui/ · features/        (shared + feature code)
backend/     fake_backend                                 (in-memory server, enforces roles)
```

## Quick start

Install dependencies once, from the repo root (this covers every app and package):

```
flutter pub get
```

Run one app:

```
cd apps/customer_app
flutter run
```

Check everything:

```
dart run melos run analyze
dart run melos run test
```

## Requirements

- Flutter 3.35+ / Dart 3.9+ (pub workspaces)
- Android SDK and/or Xcode to run the apps
