# practise_multi_app_monorepo

> **You are on `feature/white-label-apps`.** This branch practises white-label
> apps. Start with **[docs/white-label.md](docs/white-label.md)**. The rest of
> this README describes the role-based project it builds on.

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
Melos, keeping apps separate, references).
Build order and status: **[docs/roadmap.md](docs/roadmap.md)**.

## Role-based vs white-label

| | Role-based apps on one platform (**this project**) | White-label apps |
|---|---|---|
| Idea | Different apps for different users of **one** business | **The same app**, rebranded for many client businesses |
| Features | Different per app (catalog vs delivery jobs vs dashboard) | Mostly the same for every client |
| What changes per app | Features, permissions, colours | Name, logo, colours, app ID, store listing, config |
| Backend | One shared backend; roles enforced there | One backend with a tenant (client) ID, or one per client |
| Typical setup | Separate app folders that each pick packages | One app with a flavor / config per client |

White-label is practised separately on the
**[`feature/white-label-apps`](https://github.com/Bornmajor/practise_multi_app_monorepo/tree/feature/white-label-apps)**
branch. Its plan and real-world examples are in
[`docs/white-label.md`](https://github.com/Bornmajor/practise_multi_app_monorepo/blob/feature/white-label-apps/docs/white-label.md)
on that branch.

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
