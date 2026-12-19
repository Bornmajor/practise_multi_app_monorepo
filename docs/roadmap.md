# Roadmap

How to build the three apps step by step. Rules and structure are in
[architecture.md](architecture.md); this file is the build order.

After **every** step, run from the repo root:

```
dart run melos run check:deps
dart run melos run analyze
dart run melos run test
```

---

## Where we are

### ✅ Phase 0: structure
- Workspace root with Melos scripts (`analyze`, `test`, `test:dart`, `test:flutter`,
  `format`) and shared lints. Importing a package your pubspec doesn't list is an error.
- Three app shells (`customer_app`, `courier_app`, `admin_app`).
  - Each has its own pubspec gate, its own palette in `lib/brand/`, a placeholder
    `HomeMenu` and 2 smoke tests.
  - Each starts on the login screen with a **fake** sign-in button that checks nothing yet.
- `design_system`: `AppColors` (filled in per app), `AppTheme.build`, `AppSpacing`,
  `AppRadius`, `AppPrimaryButton`, `AppSectionCard`.
- 8 feature packages: placeholder screens, plus empty `data/` and `domain/` folders.

### ✅ Phase 1: data and backend (pure Dart, tested)

| Package | Status |
|---|---|
| `core` | `Result`, `Success`, `Failure(message, statusCode)`, `AppEnvironment` |
| `domain` | `User`, `Role`, `Product`, `Order`, `OrderItem`, `OrderStatus`, with JSON |
| `api_client` | `ApiClient` (`get`/`post`/`patch`, token handling, everything returns a `Result`) and the `ApiTransport` interface |
| `auth` | `AuthRepository(api, appRole)` with `signIn` and `signOut` |
| `backend/fake_backend` | All endpoints with role checks. Endpoints and practice accounts: architecture.md section 4 |

### ✅ Light features (all 3 apps wired to the fake backend)

| App | Features working |
|---|---|
| customer_app | login, catalog with search, my orders + tracking |
| courier_app | login, delivery jobs (accept, picked up, delivered), my deliveries (same tracking feature) |
| admin_app | login, dashboard stats, user management |

Each app has a composition root in `lib/di/app_dependencies.dart`. No state
management package or router yet: screens use `AppAsyncView` and plain
`Navigator`. Picking Riverpod/Bloc and go_router is still the first Phase 2 decision.

**Still placeholders:** `feature_checkout` and `feature_live_location`. There's no
cart yet, so customers can't place new orders from the app.

**Known limitation:** each running app has its own in-memory FakeBackend, so a
status change in courier_app is not visible in customer_app until Phase 7.

### ✅ Scaling groundwork (done early, from Phases 5 and 6)

| Item | Where |
|---|---|
| Dependency checker, run as `check:deps` and in CI | `tools/check_dependencies.dart`, `tools/dependency_rules.yaml` |
| Shared app start-up (theme, login → home, sign-out, menu, env banner) | `packages/shell/app_bootstrap`; all 3 apps use it |
| CI: dependency rules + analyze and test only affected packages | `.github/workflows/ci.yml` |
| dev / staging / prod for **customer_app** (Dart side + Android flavors) | [flavors.md](flavors.md) |
| `HttpTransport` for real servers | `packages/data/api_client` |

---

## Phase 2: customer_app end to end

**Decide first (it affects all apps):** pick one state management approach
(Riverpod *or* Bloc) and one router (`go_router`). Add them to the packages that
need them, never to the root pubspec.

1. **Composition root in customer_app**
   - Create `lib/di/` (or the providers, if you use Riverpod).
   - Build `FakeBackend()` → `ApiClient(transport: …)` →
     `AuthRepository(api: …, appRole: Role.customer)`.
   - Add `auth`, `api_client` and `fake_backend` to customer_app's pubspec.
   - **Done when** the app starts, and nothing besides the app shell imports
     `fake_backend` (rule 11).

2. ✅ **Real login in `feature_login`** *(done)*
   - Add email and password fields, a loading state, and the error message from
     `Failure.message`.
   - Accept the `AuthRepository` (or a sign-in callback) through the constructor.
     The feature must not create it itself.
   - **Done when** `amina@customer.test` gets in, and `baraka@courier.test` sees
     "This is a courier account…".
   - Write a widget test for the error case.

3. **Catalog in `feature_catalog`**
   - Add a `CatalogRepository` in `lib/src/data/` that calls `GET /products`.
   - Show the list with prices (convert cents to a display string).
   - Add a cart (quantity per product).
   - **Design question:** where does the cart live? Catalog fills it and checkout
     reads it, but features can't import each other (rule 2).
     - Option A: a `CartItem` model in `domain` plus the cart state held in the app shell.
     - Option B: a small shared `packages/data/cart` package.
   - **Done when** you can add items and see the total.

4. **Checkout in `feature_checkout`**
   - `POST /orders` with only `productId` and `quantity`. Never send prices.
   - On success, the shell navigates to tracking with the new order id.
   - **Done when** an order is created and its server-calculated total is shown.

5. ✅ **Order tracking in `feature_order_tracking`** *(done)*
   - `GET /orders/{id}`, plus a "My orders" list from `GET /orders/mine`.
   - Add a refresh (pull-to-refresh, or polling every few seconds).
   - **Done when** the stepper shows the real status.

6. **Routing:** replace `HomeMenu`'s `Navigator.push` calls with `go_router` in the
   shell. Redirect to login when signed out.

7. **Tests:** one widget test per feature, using a fake repository. Update the
   app's smoke test.

---

## Phase 3: courier_app

1. Composition root like in Phase 2, with `appRole: Role.courier`.
   - **Reuse** `feature_login` and `feature_order_tracking` unchanged. If you have
     to edit them for the courier, the design is leaking.
2. **`feature_delivery_jobs`:** `GET /courier/jobs` and accept with
   `POST /courier/jobs/{id}/accept`. Handle a **409** ("someone else took it").
3. **Status buttons:** "Picked up" and then "Delivered" (`PATCH /orders/{id}/status`).
4. **`feature_live_location`:** first native plugin. **`geolocator` is already added** to
   this package's pubspec (leak-tested: it ships only in courier_app). Still to do:
   - Add the location permission **only** to courier_app's `AndroidManifest.xml`
     and `Info.plist`.
   - **Done when** courier_app shows coordinates, and customer_app's
     `GeneratedPluginRegistrant` does **not** mention the plugin. This is the first leak check.
5. **Cross-app check:** customer places an order, courier accepts it, and the
   customer sees the status change.
   - Each running app has its **own** in-memory FakeBackend, so this only fully
     works once there's a shared server (Phase 7).
   - Until then, check it with a unit test that uses one `FakeBackend` and two
     `ApiClient`s, like `backend/fake_backend/test`.

---

## Phase 4: admin_app

1. Composition root with `appRole: Role.admin`.
2. **`feature_admin_dashboard`:** `GET /admin/stats`, shown as cards (orders by
   status, revenue).
3. **`feature_user_management`:** `GET /admin/users` and `GET /admin/orders`.
   Optionally, let the admin change an order's status (e.g. placed → preparing,
   which couriers need).
4. **Security test:** sign in as a customer, call `/admin/users`, and confirm the
   UI shows "not allowed". The backend already refuses it, so you're testing
   that the app handles the refusal.

---

## Phase 5: Flavors and per-app identity

> **customer_app is done** on Android (see [flavors.md](flavors.md)). Left: courier_app
> and admin_app (copy the same steps), iOS schemes for all apps, icons.

1. Split each app's entry point:
   - `main_dev.dart` uses `FakeBackend`.
   - `main_prod.dart` uses a real transport (a stub that says "not configured" is
     fine for now).
   - This closes the **known gap**: `fake_backend` stops shipping in prod builds.
2. Android `productFlavors` and iOS schemes for dev, staging and prod. Use
   different app ID suffixes (`.dev`) so dev and prod install side by side.
3. `--dart-define-from-file=config/dev.json` for public config only (`AppEnvironment`).
4. Own icon and display name per app (e.g. `flutter_launcher_icons`, set per app).
5. **Done when** `flutter run --flavor dev -t lib/main_dev.dart` works for all 3 apps.

---

## Phase 6: Prove there are no leaks, and add CI

> **Done:** steps 1, 2 and the analyze/test part of step 4. Left: build checks (step 3)
> and app builds in CI.

1. **`tools/check_dependencies.dart`:** read every pubspec and fail if:
   - a feature depends on another feature
   - a non-app package depends on `backend/`
   - `feature_admin_*` or `feature_user_management` appears outside admin_app
   - Flutter appears in `foundation/*` or `data/*`
2. Add it as a Melos script: `check:deps`.
3. **Build checks:** `flutter build apk --release --analyze-size` per app. Then:
   - Search the customer and courier builds for `UserManagementScreen`; expect no hits.
   - Check that customer_app's merged manifest has no location permission.
4. **CI** (GitHub Actions): analyze, `check:deps` and tests, and build only the
   apps affected by a change.

---

## Phase 7 (optional): a real backend

1. Create `backend/server` with `dart_frog` or `shelf`. Reuse `domain`, and port
   FakeBackend's role checks.
2. Add an `HttpTransport` (using the `http` package) in `api_client`, or in a new
   `data/http_transport` package so pure tests stay dependency-free.
3. Point `main_prod.dart` at it. Now the three apps really share one database, and
   the cross-app check from Phase 3 works live.

---

## Steps where help is likely useful

- **Phase 2, step 3:** where the cart lives. This is the first real test of rule 2.
- **Phase 3, step 4:** plugin setup and permissions on Android and iOS.
- **Phase 5:** Android flavors and iOS schemes.
- **Phase 6:** the dependency checker script.
