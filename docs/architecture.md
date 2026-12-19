# Architecture

**One codebase → three apps.** This repo is a **monorepo with a modular, multi-app
architecture**: shared code lives in packages, and each app is a thin shell that
picks only the packages it needs.

**Kind of multi-app project: role-based apps on one platform.** The three apps
are for different users of the same business, with different features and one
shared backend. It is **not** white-label (one app rebranded for many client
businesses). White-label is practised on its own branch,
`white-label-apps` (see the README's "Role-based vs white-label").

| App | Users | Brand colour |
|---|---|---|
| `customer_app` | People ordering | Orange `#E65100` |
| `courier_app` | Delivery riders | Teal `#00796B` + amber |
| `admin_app` | Staff | Indigo `#283593` |

All three talk to **one shared backend** (one database, all users). The
backend — not the apps — decides what each role may see and do. For now that
backend is an in-memory fake (`backend/fake_backend`); see section 4.

---

## 1. Code organization

```
practise_multi_app_monorepo/
├── pubspec.yaml               workspace member list + Melos scripts (no app code)
├── analysis_options.yaml      one lint setup, inherited by every member
├── docs/                      this documentation
├── tools/                     check_dependencies.dart + dependency_rules.yaml
├── .github/workflows/ci.yml   CI: dependency rules, affected-only analyze + test
├── apps/                      THIN SHELLS — what gets built and shipped
│   ├── customer_app/
│   ├── courier_app/
│   └── admin_app/
├── backend/                   THE SERVER SIDE — enforces roles
│   └── fake_backend/          in-memory stand-in (real server later, Phase 7)
└── packages/
    ├── foundation/            pure Dart, no Flutter
    │   ├── core/              Result/Failure, AppEnvironment contract
    │   └── domain/            shared models: User, Role, Product, Order, OrderItem
    ├── data/                  talking to the backend
    │   ├── api_client/        doorway to the backend (transport injected by the app)
    │   └── auth/              sign-in, session, current role
    ├── ui/
    │   └── design_system/     theme, tokens, shared widgets
    ├── shell/
    │   └── app_bootstrap/     shared app start-up: theme, login → home, sign-out, menu, env banner
    └── features/              vertical slices of the product
        ├── feature_login/
        ├── feature_order_tracking/
        ├── feature_catalog/
        ├── feature_checkout/
        ├── feature_delivery_jobs/
        ├── feature_live_location/
        ├── feature_admin_dashboard/
        └── feature_user_management/
```

### Layers

| Layer | Folder | Contains | Flutter allowed? |
|---|---|---|---|
| Apps | `apps/` | Entry points, colours, which features, wiring, platform config | Yes |
| Shell | `packages/shell/` | What every app does the same way at start-up (`app_bootstrap`) | Yes |
| Features | `packages/features/` | One product capability each: screens + its own data/domain | Yes |
| UI | `packages/ui/` | Design system | Yes |
| Data | `packages/data/` | Backend access, auth | No |
| Backend | `backend/` | The server side: the one place roles are enforced | No |
| Foundation | `packages/foundation/` | Basic types and shared models | **No** |

### Inside a feature package

```
feature_x/
├── pubspec.yaml
└── lib/
    ├── feature_x.dart          PUBLIC API — the only file apps import
    └── src/                    PRIVATE — apps must not import from src/
        ├── presentation/       screens and widgets
        ├── domain/             models/logic used only by this feature
        └── data/               repositories used only by this feature
```

If a model is needed by **more than one** feature, move it to `foundation/domain`.
If it is needed by only one, keep it inside that feature.

### Inside an app shell

```
apps/customer_app/lib/
├── main.dart                   plain `flutter run` → dev
├── main_dev.dart               FakeBackend + practice account (only file importing fake_backend)
├── main_staging.dart           real server (HttpTransport)
├── main_prod.dart              real server (HttpTransport)
├── app.dart                    AppShell(title, colours, auth, home)  ← from app_bootstrap
├── brand/customer_colors.dart  this app's palette
├── di/app_dependencies.dart    composition root: repositories, given a transport
└── navigation/home_menu.dart   FeatureMenu entries: which features + how they connect
```

Courier and admin have the same files except the `main_<env>.dart` ones
(environments are only set up in customer_app so far; see [flavors.md](flavors.md)).

A shell should contain **wiring, not business logic**. If you find yourself
writing logic in an app, it probably belongs in a feature package.

---

## 2. Dependency rules

These rules are what keep the codebase scalable and stop logic leaking between apps.

### Allowed direction

Dependencies only point **down**. Nothing may depend on a layer above it.

```mermaid
graph TD
    Apps["apps/*"] --> Shell["shell/app_bootstrap"]
    Shell --> Login["feature_login"]
    Shell --> UI
    Apps --> Features["features/*"]
    Apps --> UI["ui/design_system"]
    Apps --> Domain
    Apps -. "dev only" .-> Backend["backend/fake_backend"]
    Backend --> Data
    Backend --> Domain
    Features --> UI
    Features --> Data["data/*"]
    Features --> Domain["foundation/domain"]
    Data --> Domain
    Data --> Core["foundation/core"]
```

`domain` and `core` depend on nothing at all.

### The rules

| # | Rule | Why |
|---|---|---|
| 1 | **Packages never depend on apps.** | Apps are the top. A package that knows about an app can't be reused by the others. |
| 2 | **Features never depend on other features.** The app shell connects them (e.g. catalog → checkout → tracking is chained in `customer_app/lib/navigation/home_menu.dart`). | Keeps features independent, so any app can take one without dragging others in. |
| 3 | **`foundation/*` and `data/*` are pure Dart** — no `package:flutter` imports. | Reusable by a future Dart backend, CLI tools and fast plain-Dart tests. |
| 4 | **`design_system` knows nothing about apps or features.** It defines the *shape* of a palette; apps supply the colours. | Brand-neutral, so every app can use it. |
| 5 | **Each app's `pubspec.yaml` is the gate.** Only listed packages can be compiled into that app. Each app's pubspec names what it is *not* allowed to depend on. | This is the real protection against logic leaks. Tree shaking is a bonus, not a guarantee. |
| 6 | **Admin-only packages (`feature_admin_dashboard`, `feature_user_management`) may only be listed in `admin_app`.** | Admin logic must never ship in public apps — anyone can decompile an app. |
| 7 | **Native plugins live in the one feature that needs them** (e.g. the GPS plugin will go only in `feature_live_location`). | Apps that don't use the feature never get the plugin, its code or its permissions. |
| 8 | **Import a package only through its public file** (`package:feature_x/feature_x.dart`), never `.../src/...`. | `src/` is private and free to change. |
| 9 | **Every import must be declared in that package's own `pubspec.yaml`.** | In a workspace everything resolves together, so an undeclared import can *seem* to work. The `depend_on_referenced_packages` lint is raised to an **error** in the root `analysis_options.yaml`, so it fails analysis. |
| 10 | **No secrets in any package or app.** Apps get only public config (base URL, public keys). | Anything shipped in an app can be extracted from it. |
| 11 | **Only apps may depend on `backend/*`**, to plug the fake backend in as their transport. Features never do; they only know `ApiClient`. `data/*` and `shell/*` packages may use it in `dev_dependencies` for tests only. | Swapping the fake for a real server must not touch a single feature. |
| 12 | **Security rules live in the backend, never only in an app.** Apps may *also* check (e.g. `auth` refuses a courier account in the customer app) for a clear message, but the backend must refuse anyway. | Anyone can call the API directly, skipping the apps. |
| 13 | **`shell/*` is used only by apps**, and may use features every app shares (today: `feature_login`). | Keeps start-up code in one place without letting features depend on each other. |

### Who uses what (current state)

"Listed" = in the app's own pubspec. Packages reached only through another
package are marked *(via …)*.

| Package | Depends on | customer | courier | admin |
|---|---|:-:|:-:|:-:|
| core | — | ✅ | ✅ | ✅ |
| domain | — | ✅ | ✅ | ✅ |
| api_client | core | ✅ | ✅ | ✅ |
| auth | core, domain, api_client | ✅ | ✅ | ✅ |
| fake_backend *(backend/)* | api_client, domain | ✅ dev only (`main_dev.dart`) | ✅ dev stand-in | ✅ dev stand-in |
| design_system | core | ✅ | ✅ | ✅ |
| app_bootstrap *(shell/)* | design_system, auth, core, feature_login | ✅ | ✅ | ✅ |
| feature_login | design_system, auth, core | *(via app_bootstrap)* | *(via app_bootstrap)* | *(via app_bootstrap)* |
| feature_order_tracking | design_system, api_client, core, domain | ✅ | ✅ | ❌ |
| feature_catalog | design_system, api_client, core, domain | ✅ | ❌ | ❌ |
| feature_checkout *(placeholder)* | design_system | ✅ | ❌ | ❌ |
| feature_delivery_jobs | design_system, api_client, core, domain | ❌ | ✅ | ❌ |
| feature_live_location *(placeholder)* | design_system, **geolocator** (native) | ❌ | ✅ | ❌ |
| feature_admin_dashboard | design_system, api_client, core, domain | ❌ | ❌ | ✅ |
| feature_user_management | design_system, api_client, core, domain | ❌ | ❌ | ✅ |

### What the implemented features show

| Pattern | Where to look |
|---|---|
| Shared by **all** apps | `feature_login`, used through `app_bootstrap`, which passes an `AuthRepository` set up for its role. No data/ or domain/ code of its own (empty layers are fine). |
| Shared by **two** apps | `feature_order_tracking`: identical code in customer and courier. The backend returns different orders per role, and the shell sets the title ("My orders" vs "My deliveries"). |
| **Unique** to one app | `feature_catalog` (customer), `feature_delivery_jobs` (courier), `feature_admin_dashboard` and `feature_user_management` (admin) |
| A model only one feature needs stays in that feature | `DashboardStats` in `feature_admin_dashboard/lib/src/domain/` |
| Features connected only by the shell | customer `home_menu.dart`: catalog → checkout → my orders |
| Composition root | `apps/*/lib/di/app_dependencies.dart`: the one place repositories are created |
| Shared loading / error UI | `AppAsyncView` in `design_system` |

Every feature follows the same three layers:

```
lib/src/data/          XRepository     ApiClient → JSON → domain models (Result)
lib/src/domain/        pure functions   e.g. searchProducts, nextCourierAction
lib/src/presentation/  screens          receive the repository via constructor
test/                  unit tests for the domain/ logic
```

### How the rules are enforced

| How | What it catches |
|---|---|
| **`tools/check_dependencies.dart`** (rules in `tools/dependency_rules.yaml`), run with `dart run melos run check:deps` and in CI | Wrong layer direction (rules 1, 2, 4, 11, 13), Flutter in pure-Dart layers (3), app-only features reaching other apps even indirectly (6), `src/` imports across packages (8) |
| Lints: `depend_on_referenced_packages` (error), `always_use_package_imports` | Undeclared imports (9) |
| Each app's pubspec gate + comments listing forbidden packages | Makes the intent visible when editing |
| Build-output checks (section 6) | Proof that nothing leaked into the final app |
| Code review | Rules 7, 10, 12, which a script can't fully judge |

Example failure (a feature depending on another feature):

```
Dependency rule violations (1):
  - feature_catalog (feature) depends on feature_checkout (feature): feature may only use foundation, data, ui
```

Check what each app actually pulls in at any time:

```
dart run melos list --graph
```

---

## 3. Design system

**Shared by every app:** spacing (`AppSpacing`), corner radius (`AppRadius`),
theme building (`AppTheme.build`), widgets (`AppPrimaryButton`, `AppSectionCard`),
and status colours (`success`, `warning`, `danger`).

**Different per app:** brand colours only.

How it works:

1. `design_system` defines `AppColors` — the list of colours every app must provide.
2. Each app fills it in, in its own `lib/brand/<app>_colors.dart`.
3. The app passes it in: `theme: AppTheme.build(customerColors)`.
4. Features read colours with `context.appColors.primary` (or `Theme.of(context).colorScheme`).

**Rule:** features never hard-code `Color(0xFF...)`. If they did, that colour
would look the same in all three apps and per-app branding would break.

To change an app's colours, edit only its `brand/` file.

---

## 4. Backend and data flow

```
 feature  ──►  ApiClient  ──►  ApiTransport  ──►  FakeBackend   (now: in memory)
 (screen)     (adds token,     (interface)         HttpTransport (later: real server)
              returns Result)
```

- **`ApiClient`** (data/api_client) sends HTTP-shaped requests (`GET /orders/mine`),
  attaches the session token, and turns every outcome into a `Result`, so
  features never catch exceptions.
- **`ApiTransport`** is an interface. The app decides which one to plug in.
- **`FakeBackend`** (backend/fake_backend) is one database shared by all three
  apps, and it checks the role on **every** request:

| Endpoint | Allowed for |
|---|---|
| `POST /auth/login` | anyone |
| `GET /products` | any signed-in user |
| `POST /orders` | customer (prices are taken from the server, never from the app) |
| `GET /orders/mine` | customer (own orders), courier (assigned orders) |
| `GET /orders/{id}` | owner, assigned courier, admin. Others get **404**, so they can't even learn the order exists |
| `GET /courier/jobs`, `POST /courier/jobs/{id}/accept` | courier (second courier gets **409**) |
| `PATCH /orders/{id}/status` | assigned courier (preparing → pickedUp → delivered), admin |
| `GET /admin/users`, `/admin/orders`, `/admin/stats` | admin |

- **`AuthRepository`** (data/auth) is created by each app with its own role
  (`appRole: Role.customer`). Signing in with the wrong kind of account gets a
  clear message, and no session is kept.

**Practice accounts** (fake, defined in `backend/fake_backend/lib/src/seed_data.dart`),
all with password `practise123`:

| Email | Role |
|---|---|
| `amina@customer.test` | customer |
| `juma@customer.test` | customer (owns seed order `o1`) |
| `baraka@courier.test` | courier |
| `chausiku@admin.test` | admin |

**Known gap, fixed in Phase 5:** while an app depends on `fake_backend` from its
normal `main.dart`, the fake server code ships inside that app's build. In Phase 5
only `main_dev.dart` will import it; prod builds will use the real transport, and
`fake_backend` will be absent from them.

---

## 5. Melos

### What it is for

Pub workspaces (built into Dart) already **resolve** all packages together: one
`flutter pub get`, one lock file. They don't help you **operate** on 17 packages.
Melos is a command-line tool that does that:

- **Run one command in every package:** `melos exec -- flutter analyze` instead of
  `cd`-ing into 17 folders.
- **Named scripts:** `melos run test`, so everyone (and CI) runs checks the same way.
- **Filters:** only packages with a `test/` folder, only pure-Dart ones, only one
  app (`--scope=customer_app`), or only packages changed since `main` (`--diff=main`).
  This is how CI stays fast as the repo grows.
- **See the structure:** `melos list --graph` shows what each package depends on.
- **Versioning and changelogs** (`melos version`), for teams that publish
  packages. Not needed here.

Melos is **optional**: the project works without it. It's a convenience layer
on top of the workspace. It was made by Invertase for the FlutterFire repo.

### Where it lives

| What | Where |
|---|---|
| Its **configuration** (the scripts) | Root `pubspec.yaml`, under the `melos:` key |
| Declared as a **dependency** | Root `pubspec.yaml` → `dev_dependencies: melos: ^7.0.0` |
| Exact **version** locked | Root `pubspec.lock` (currently 7.8.2) |
| The **downloaded code** | Your machine's shared pub cache, e.g. `%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\melos-7.8.2`, the same place every package you download lives. It is **not** inside this repo. |
| How it's **run** | `dart run melos …` from the repo root. `dart run` finds it through the root's package list (`.dart_tool/package_config.json`) |

It is **not installed globally**: typing just `melos` won't work. Many teams run
`dart pub global activate melos` once so they can type `melos run test`. Both
ways run the same tool with the same config.

It is a **root-only dev dependency**, so it never ends up in any app build.

### Commands

| Command | What it does |
|---|---|
| `dart run melos run analyze` | `flutter analyze` in all 18 members |
| `dart run melos run test` | Runs both test scripts below |
| `dart run melos run test:dart` | `dart test` in pure-Dart packages (domain, api_client, auth, fake_backend) |
| `dart run melos run test:flutter` | `flutter test` in Flutter packages and apps |
| `dart run melos run check:deps` | Checks the dependency rules (section 2) |
| `dart run melos run format` | Formats all Dart code |
| `dart run melos list --long` | Lists every member and its path |
| `dart run melos list --graph` | Shows what each package depends on |

### Testing and building only some apps

Melos filters work because Melos reads every member's pubspec and builds a
dependency graph. "An app" usually means **the app plus every package it uses**,
so add `--include-dependencies`.

| Goal | From the repo root (Melos) |
|---|---|
| Analyze one app | `dart run melos run analyze --scope=admin_app` |
| Test one app and all its packages | `dart run melos run test --scope=customer_app --include-dependencies` |
| Two apps out of three | `dart run melos run test --scope=customer_app --scope=courier_app --include-dependencies` |
| Everything except one app | `dart run melos run analyze --ignore=admin_app` |
| What does a shared package affect? | `dart run melos list --scope=feature_order_tracking --include-dependents` |
| Only what changed since main (CI) | `dart run melos run test --diff=origin/main --include-dependents` |

Inside one app's folder (checks only that folder, not its packages):

```
cd apps/customer_app
flutter analyze
flutter test
flutter run
```

**Building** is always per app, run inside the app's folder:

```
cd apps/courier_app
flutter build apk --release        # Android
flutter build ipa --release        # iOS (macOS + Xcode)
flutter build apk --analyze-size   # what takes up space
```

**In CI** ([`.github/workflows/ci.yml`](../.github/workflows/ci.yml)): every run checks
the dependency rules. Pull requests then analyze and test only packages changed
since the target branch plus everything that depends on them
(`--diff=origin/<target> --include-dependents`); a docs-only change skips both.
Pushes to `main` and `role-based-apps` check everything. App builds are not in
CI yet; when added, use a matrix with one job per app × flavor.

---

## 6. Keeping apps separate (no logic or data leaks)

### What makes app A different from B and C

Three things decide what ends up in an app's build:

| Layer | Decides | Effect |
|---|---|---|
| **App's `pubspec.yaml`** (the gate) | What is **allowed** in | Packages that are not listed cannot be imported, and their native plugins are not added |
| **Imports from `main.dart`** | What is **used** | Only code reachable from the entry point is compiled. Tree shaking removes the rest. |
| **Native project** (`android/`, `ios/`) | The app's **identity** | Own app ID, name, icon, permissions and signing |

What `flutter build apk` does in, say, `apps/customer_app`:

1. Follows **only this app's** dependencies from its pubspec. The workspace has one lock file, but the build starts here.
2. Finds native plugins in that dependency tree only, and writes `GeneratedPluginRegistrant`.
3. Gradle compiles only those plugins and merges only their manifest permissions.
4. Compiles Dart starting from `lib/main.dart`. Packages that are never imported are never compiled.
5. Tree shaking (release build) removes unused classes, even in packages that are used.
6. Bundles only the assets declared by the app and its packages, then packages and signs the APK with the app's own ID.

This was checked with release APKs: geolocator appears only in courier,
`CatalogScreen` only in customer, and `UserManagementScreen` only in admin.

**The fake backend:** tree shaking cannot remove code that is used, so the fix is
to import `fake_backend` only from the dev entry point. **Done for customer_app:**
its prod release APK contains no `FakeBackend` and no practice accounts, while
the dev APK does (see [flavors.md](flavors.md#verified-customer_app-release-apks-arm64)).
courier_app and admin_app still import it from `main.dart` until they get flavors.

### How each leak type is prevented

| Leak type | Prevention |
|---|---|
| Dart code / logic | The app's pubspec gate (rule 5) |
| Native plugins | Plugins live inside the one feature that needs them (rule 7) |
| Permissions | Each app has its own `AndroidManifest.xml` / `Info.plist` |
| Assets | Assets belong to the package that uses them |
| Identity | Separate bundle IDs (`com.practise.customer_app`, `.courier_app`, `.admin_app`), names and icons; separate signing keys later |
| Config / secrets | Per-app public config only (rule 10) |
| Data | The backend enforces roles (rule 12). A customer token calling an admin endpoint gets a 403, and this is tested in `backend/fake_backend/test`. Keeping admin code out of public apps is a second layer, not the main protection. |

**Verification (repeat in Phase 6, after flavors):**
- Build each app with `flutter build apk --analyze-size`.
- Confirm the customer app has no location plugin in `GeneratedPluginRegistrant`.
- Confirm the customer app has no background-location permission in its merged manifest.
- Search the customer and courier builds for `UserManagementScreen`. Expect no hits.

---

## 7. How to add things

### A new feature
1. Create `packages/features/feature_x/` with `pubspec.yaml` (`resolution: workspace`)
   and `lib/feature_x.dart` exporting from `lib/src/`.
2. Add `packages/features/feature_x` to the `workspace:` list in the root `pubspec.yaml`.
3. Depend only on lower layers (section 2). Never on another feature.
4. List it in the pubspec of each app that should have it, then wire it up in that
   app's navigation.
5. If only certain apps may have it, add it under `restricted:` in `tools/dependency_rules.yaml`.
6. Run `flutter pub get` at the root, then `dart run melos run check:deps` and `dart run melos run analyze`.

### A new app
1. From `apps/`: `flutter create --platforms=android,ios --org com.practise --project-name x_app x_app`.
   - The `android/` and `ios/` folders are **generated** by this command from the
     Flutter SDK's built-in templates. Nobody writes them by hand.
   - `--platforms=android,ios` skips web/desktop folders.
   - `--org com.practise` makes the app ID `com.practise.x_app`, which gives each app
     its own identity, so they install side by side on one phone.
   - All three existing apps were created exactly this way.
2. Delete the generated `pubspec.lock` and `analysis_options.yaml` (the workspace root owns both).
3. Add `resolution: workspace` to its pubspec, plus `app_bootstrap` and only the packages it needs.
4. Add `lib/brand/x_colors.dart`, then copy `app.dart`, `di/app_dependencies.dart` and
   `navigation/home_menu.dart` from an existing app: `AppShell` and `FeatureMenu` do the rest.
5. Add `apps/x_app` to the root `workspace:` list and run `flutter pub get` at the root.
6. For dev / staging / prod, follow [flavors.md](flavors.md).

### A new package
Packages are written by hand: a package is just a folder with a `pubspec.yaml` and a
`lib/` folder. (`flutter create --template=package <name>` also works, but it
generates extra files we would delete.)

---

## 8. Scalability and limits

**In short:** the code scales well. The limit is not a number of apps. It is
reached when apps stop sharing enough code, or teams stop moving together.

### Code growth

What keeps it readable: every feature has the same shape and features never
depend on each other, layers stay flat however many apps there are, and app
shells stay thin.

What breaks first, and the fix:

| Problem | Starts to hurt | Fix |
|---|---|---|
| App shells duplicated (`app.dart`, login page, home menu) | ~4+ apps | Shared `app_bootstrap` package (done) |
| Dependency rules checked only by people | ~2+ developers / ~20+ packages | Dependency checker in CI (done) |
| `domain` collects every model | ~15–20+ models | Split by area: `orders_domain`, `users_domain`, … |
| `design_system` fills with one-off widgets | Gradually | Only add a widget once 2+ features use it |
| Boilerplate for each new package | Every package | A template generator (e.g. `mason`) |
| `app_dependencies.dart` grows with features | ~10+ features per app | Each feature exposes one setup function |

### How far it grows

There is no official cut-off. These are rough guidelines for Flutter + pub
workspace + Melos:

| Size | Status |
|---|---|
| 2–5 apps, up to ~50 packages, 1–2 teams | Ideal (this repo: 3 apps, 17 members) |
| 5–15 apps, ~50–150 packages, a few teams | Works with: dependency checker, affected-only CI (`--diff`), shared bootstrap, `CODEOWNERS`, templates |
| 15+ apps or many independent teams | Reconsider: split into smaller monorepos by business area, or adopt heavier build tooling (e.g. Bazel) |

### Signs it is no longer the right fit

Watch for these whatever the app count:

1. Apps share little code (less than roughly a quarter).
2. Teams need different versions of a package or of the Flutter SDK.
3. Apps have different owners or release rhythms (a partner builds one, or one is sold off).
4. Some people must not see some apps' code. GitHub cannot hide part of a repo, and `CODEOWNERS` controls who reviews, not who reads.
5. CI is too slow even with affected-only runs.
6. Apps move to different technologies (e.g. native Swift/Kotlin).

### Limitations

- **One Flutter SDK and one version of each dependency** for all apps (one `pubspec.lock`). This is the biggest Flutter-specific limit.
- **Large blast radius.** A breaking change in a shared package breaks every app using it. The upside: you find out in the same PR.
- **Melos is not a build system.** It runs commands across packages, with no build cache or remote builds.
- **IDE and analyzer load** grow with the number of packages.
- **Native setup is not shared.** Each app has its own `android/` and `ios/` folders, multiplied by flavors.
- **It relies on discipline.** The structure stays clean only if the rules are followed, so automate them.

**Before adding a 4th app:**
1. ~~The dependency checker.~~ Done (`tools/check_dependencies.dart`).
2. ~~`app_bootstrap`.~~ Done (`packages/shell/app_bootstrap`).
3. ~~Affected-only CI.~~ Done (`.github/workflows/ci.yml`).
4. Later, split `domain` once it grows.

---

## 9. Where this architecture comes from

This is not copied from one source. It combines well-established patterns:

| Idea in this project | Reference |
|---|---|
| `app` / `feature` / `core` modules; features never depend on each other; the app wires them | Android's official **"Guide to app modularization"** (developer.android.com) and Google's sample app **Now in Android** (GitHub: `android/nowinandroid`). **Closest match**: its Gradle modules map almost one-to-one onto our Dart packages. |
| Dependencies only point down/inward; pure Dart at the bottom | The **dependency rule** from Robert C. Martin's *Clean Architecture* |
| Splitting a Flutter app into local packages by layer | **Very Good Ventures**' layered architecture and project templates |
| Many packages in one repo managed with Melos | **Melos**, created by Invertase to manage the **FlutterFire** repo; **pub workspaces** (dart.dev → "Pub workspaces") |
| One repository for many products | The **monorepo** approach, e.g. Google's 2016 paper *"Why Google Stores Billions of Lines of Code in a Single Repository"* |
| Separate customer / driver / merchant apps for one platform | A common pattern at ride-hailing and delivery companies (e.g. Uber has written publicly about shared mobile code across its apps) |
| Per-app colours through a theme extension | Flutter's `ThemeExtension` API and the "design tokens" idea from design systems |

**Our own choices** (other teams name and group these differently):
- the `foundation / data / ui / features` folder names (Now in Android puts all of these under `core/`)
- the numbered list of dependency rules
- keeping each app's palette inside the app rather than in the design system

---

## 10. Roadmap

Step-by-step tasks, "done when" checks and current status:
**[roadmap.md](roadmap.md)**. Summary:

| Phase | Goal | Status |
|---|---|---|
| 0 | Workspace skeleton, 3 app shells, design system with per-app colours | ✅ Done |
| 1 | Real `core`/`domain`/`api_client`/`auth` + a fake in-memory backend enforcing roles | ✅ Done |
| 2 | customer_app end to end (login → catalog → checkout → tracking) | In progress: login, catalog (search) and tracking done; cart + checkout left |
| 3 | courier_app: jobs + live location (first native plugin) | |
| 4 | admin_app: dashboard + user management | |
| 5 | Flavors (dev / staging / prod) and per-app identity | |
| 6 | Dependency-rule checker, leak verification, CI | |
| 7 | *(optional)* Real Dart backend in the monorepo enforcing roles | |
