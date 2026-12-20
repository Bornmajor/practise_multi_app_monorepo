# Interview notes: defending this architecture

The short version of what matters, for explaining this project in an interview.

## The core ideas

1. **What it is.** Role-based apps on one platform, built as a modular monorepo: one codebase, separate customer, courier and admin apps, one shared backend.
2. **Why.** One business with different users. Share domain, auth and the design system; ship cross-app changes in one PR; keep each app small and focused.
3. **How apps stay separate.** The pubspec decides what is **allowed**, imports decide what is **used**, and tree shaking removes the rest. Proven by inspecting release APKs.
4. **Security lives in the backend.** Keeping admin code out of the customer app is a second layer. The real protection is the server returning 403.
5. **Layers and rules.** Apps → shell → features → design system / data → foundation. Dependencies point down only; features never depend on each other. Enforced in CI by `tools/check_dependencies.dart`.

## Questions to expect

| They ask | You answer |
|---|---|
| Why not one app with role checks? | Smaller apps, fewer permissions, no admin code on customers' phones, separate store listings and release control |
| Why not separate repos? | No duplicated code, one PR for cross-app changes, consistent quality |
| How do you stop leaks? | Pubspec gate, native plugins only in the feature that needs them, APK inspection, roles enforced in the backend |
| How does it scale? | Fine to roughly 5–15 apps with automation. Limits: one SDK and lock file, blast radius, discipline |
| How do you enforce the rules? | A dependency checker runs in CI; analyzer errors on undeclared imports |
| How is CI kept fast? | Pull requests analyze and test only changed packages and their dependents (`melos --diff`) |
| Environments? | dev/staging/prod per app: `main_<env>.dart` + `--dart-define-from-file` + Android productFlavors / iOS schemes. Only the dev entry point imports the fake backend |

## What makes you stand out

- **You verified it.** "I inspected the release APKs and merged manifests to prove each app only contained its own code."
- **You know the trade-offs** and say them first: one lock file for all apps, iOS flavors not done yet, the fake backend still in courier and admin builds.
- **You can name the sources:** Android's modularization guide and Now in Android, Clean Architecture's dependency rule, Melos from FlutterFire.

## The 30-second pitch

> "I built a Flutter monorepo that produces three role-based apps (customer,
> courier, admin) from one codebase, using pub workspaces and Melos. Shared code
> lives in layered packages, and each app is a thin shell whose pubspec acts as
> a gate, so it only ships what it needs, which I verified by inspecting the
> release APKs. The dependency rules are checked in CI, pull requests only test
> what changed, and the customer app has dev, staging and prod flavors where
> only dev contains the fake backend. Security is enforced server-side by role.
> The main limit is that all apps share one Flutter SDK and dependency versions."
