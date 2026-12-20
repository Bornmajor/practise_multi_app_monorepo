# Flutter Multi-App Monorepo: One Codebase, Many Apps

> **You are on `white-label-apps`.** This branch practises white-label
> apps. Start with **[docs/white-label.md](docs/white-label.md)**. The rest of
> this README describes the role-based project it builds on. Overview of both
> tracks: the `main` branch README.

A practice project: **one Flutter codebase that builds three separate apps**
(customer, courier, admin) for a mini delivery platform. Each app ships only
the code it needs and has its own colours.

**What kind of multi-app project this is:** *role-based apps on one platform*,
built as a modular monorepo. The three apps serve **different users of the same
business** (people ordering, riders, staff), have **different features**, and
share **one backend**. Think Uber / Uber Driver, or Bolt / Bolt Driver.
This is **not** white-label (see [Role-based vs white-label](#role-based-vs-white-label)).

Full details: **[docs/architecture.md](docs/architecture.md)**
(code organization, dependency rules, design system, backend and test accounts,
Melos, keeping apps separate, scalability and limits, references).
Build order and status: **[docs/roadmap.md](docs/roadmap.md)**.
dev / staging / prod (set up in customer_app): **[docs/flavors.md](docs/flavors.md)**.
Explaining this project in an interview: **[docs/interview-notes.md](docs/interview-notes.md)**.

## Role-based vs white-label

| | Role-based apps on one platform (**this project**) | White-label apps |
|---|---|---|
| Idea | Different apps for different users of **one** business | **The same app**, rebranded for many client businesses |
| Features | Different per app (catalog vs delivery jobs vs dashboard) | Mostly the same for every client |
| What changes per app | Features, permissions, colours | Name, logo, colours, app ID, store listing, config |
| Backend | One shared backend; roles enforced there | One backend with a tenant (client) ID, or one per client |
| Typical setup | Separate app folders that each pick packages | One app with a flavor / config per client |

White-label is practised on **this branch**. Its plan and real-world examples
are in **[docs/white-label.md](docs/white-label.md)**. The role-based project
lives on the
[`role-based-apps`](https://github.com/Bornmajor/practise_multi_app_monorepo/tree/role-based-apps)
branch.

## Layout

```
apps/        customer_app · courier_app · admin_app       (thin shells)
packages/    foundation/ · data/ · ui/ · shell/ · features/ (shared + feature code)
backend/     fake_backend                                 (in-memory server, enforces roles)
```

## Quick start

Install dependencies once, from the repo root (this covers every app and package):

```
flutter pub get
```

Run one app (customer_app starts its dev flavor):

```
cd apps/customer_app
flutter run
```

customer_app in a specific environment (see [flavors.md](docs/flavors.md)):

```
flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=config/prod.json
```

Check everything:

```
dart run melos run check:deps   # dependency rules
dart run melos run analyze
dart run melos run test
```

The same checks run in CI on every push and pull request ([ci.yml](.github/workflows/ci.yml));
pull requests only check the packages they affect.

Check or test only one app (plus the packages it uses):

```
dart run melos run test --scope=customer_app --include-dependencies
```

More commands (two apps, CI, building): [architecture.md › Testing and building only some apps](docs/architecture.md#testing-and-building-only-some-apps).
Why app A's build differs from B and C: [architecture.md › What makes app A different](docs/architecture.md#what-makes-app-a-different-from-b-and-c).

## Requirements

- Flutter 3.35+ / Dart 3.9+ (pub workspaces)
- Android SDK and/or Xcode to run the apps
