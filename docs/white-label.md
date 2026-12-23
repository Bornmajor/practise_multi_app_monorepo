# White-label apps: architecture

> Branch: `white-label-apps`. One **restaurant ordering app** (`apps/order_app`)
> that every client restaurant gets as *its own* branded app. The role-based
> project (customer / courier / admin apps) lives on the `role-based-apps` branch;
> this branch started fresh from its shared packages.

## 1. What white-label means

**One app, rebranded for many client businesses.** A company builds a product
once (for example, a restaurant ordering app) and sells it to many clients.
Each client gets what looks like *their own* app in the stores, with their name,
logo, colours, app ID and store listing, but underneath it is the same code.

| | Role-based (`role-based-apps`) | White-label (this branch) |
|---|---|---|
| Who the apps are for | Different users of **one** business | The **same** kind of user, for **many** businesses |
| Features | Different per app | Mostly the same; a few switched on/off per client |
| What changes per build | Which feature packages are included | Brand + config: name, logo, colours, app ID, API tenant, feature flags |
| Code layout | One app folder per role | Usually **one** app folder, one **flavor** per client |
| Main risk | Admin code leaking into the customer app | Client A's logo, keys or data showing up in client B's app |

Both patterns live happily in a monorepo, and you can combine them (e.g. a
white-label *customer* app per restaurant, plus one shared courier app).

## 2. Real-world examples

White-label is common wherever many small businesses each want "their own app"
but cannot afford to build one:

| Sector | Examples | What the client gets |
|---|---|---|
| Restaurants / food ordering | **ChowNow**, Olo-powered restaurant apps | A branded ordering app for one restaurant or chain |
| Fitness studios and gyms | **Mindbody** branded apps, **Glofox**, **Trainerize** | A gym's own app for class booking, memberships, workouts |
| E-commerce | **Tapcart** (branded shopping apps for Shopify stores) | A store's own shopping app with push notifications |
| Churches and non-profits | **Subsplash** | A church-branded app for sermons, events, giving |
| Taxi / delivery startups | **Onde**, Jungleworks (Yelo) | A ready rider + driver app pair under the startup's brand |
| Banking | **Backbase**, Temenos digital banking | A bank's own mobile banking app built on a shared platform |

The common business reason: **build once, sell many times**. Each new client
costs branding and configuration, not a new app.

*(Vendors and their offerings change over time; treat these as illustrations
of the pattern, not endorsements.)*

## 3. Code organization

**Code is shared, clients are data.** Nothing client-specific is written in
Dart: no client file in `lib/`, no `main_<client>.dart`, no `if (client == ...)`.

```
practise_multi_app_monorepo/
├── apps/
│   └── order_app/                    THE white-label app (one codebase)
│       ├── clients/                  WHO: one folder per client, data only
│       │   ├── README.md             keys + how to add a client
│       │   ├── mama_pilau/           client.json + logo.png
│       │   └── coast_grill/          client.json + logo.png
│       ├── config/                   WHERE: dev.json · staging.json · prod.json
│       ├── android/app/build.gradle.kts   flavors: client × env
│       ├── lib/
│       │   ├── main_dev.dart         fake backend + practice login
│       │   ├── main_staging.dart     real server over HTTP
│       │   ├── main_prod.dart        real server over HTTP
│       │   ├── app.dart              title + colours from ClientConfig
│       │   ├── brand/default_colors.dart   look of the built-in demo client
│       │   ├── di/app_dependencies.dart    creates and wires repositories
│       │   └── navigation/home_menu.dart   menu; optional features per client
│       └── test/app_test.dart
├── packages/
│   ├── foundation/core/              AppEnvironment (where) + ClientConfig (who), pure Dart
│   ├── foundation/domain/            shared models
│   ├── data/api_client/              fake or HTTP transport
│   ├── data/auth/                    sign-in
│   ├── ui/design_system/             theme + AppColors.fromBrand (knows no clients)
│   ├── shell/app_bootstrap/          AppShell, FeatureMenu: login → home → sign-out
│   └── features/                     catalog · checkout · order_tracking · login
├── backend/fake_backend/             in-memory server for dev and tests
├── tools/check_dependencies.dart     layer rules + "no client values in Dart code"
├── tools/generate_client_assets.dart logo + colour → Android icon and splash
└── .github/workflows/ci.yml          check:deps, analyze, test
```

| Layer | Packages | May use |
|---|---|---|
| foundation | core, domain | nothing (pure Dart) |
| data | api_client, auth | foundation |
| ui | design_system | foundation |
| feature | catalog, checkout, order_tracking, login | foundation, data, ui (never another feature) |
| shell | app_bootstrap | the layers above |
| app | order_app | everything |

`tools/dependency_rules.yaml` holds these rules; `check:deps` enforces them in CI.

### Every build answers three questions

| Question | Answered by | Chosen with |
|---|---|---|
| Which code? | `lib/main_<env>.dart` + packages | `-t lib/main_dev.dart` |
| Where does it connect? | `config/<env>.json` | `--dart-define-from-file=config/dev.json` |
| Who is it for? | `clients/<id>/client.json` | `--dart-define-from-file=clients/mama_pilau/client.json` |

From `apps/order_app`:

```
flutter run --flavor mamaPilauDev -t lib/main_dev.dart \
  --dart-define-from-file=config/dev.json \
  --dart-define-from-file=clients/mama_pilau/client.json
```

`ClientConfig.fromDefines()` reads the client as **compile-time constants**, so
a build holds only its own client. Never load all clients' JSON at runtime:
every app would ship every client. Without a client file the app runs as the
built-in `demo` client.

### Rules

1. **Clients are data.** A new client is a new folder, never new Dart code.
2. **Entry points are per environment**, not per client: 3 main files for any number of clients.
3. **Shared packages know no clients.** `check:deps` fails if a client id, name
   or tenant appears in any `.dart` file, or if `CLIENT_ID` ≠ its folder name.
4. **Flags hide, the backend forbids.** A hidden feature still ships in the APK.
5. **Tenant comes from the backend.** Data is scoped by `tenantId`, checked on
   the server from the signed-in user; the app never filters other clients' data.
6. **Only public values** in `client.json` and `config/`: anything in an app can be extracted.

### What each piece does per client

| Piece | How | Status |
|---|---|---|
| Name, tenant, flags | `CLIENT_NAME`, `TENANT_ID`, `CLIENT_FEATURES` → `ClientConfig` | ✅ |
| Colours | `BRAND_*` hex → `AppColors.fromBrand` | ✅ |
| Optional features | `client.has(ClientFeatures.orderTracking)` in the home menu | ✅ |
| Leak guard | `check:deps` | ✅ |
| App ID and name | Android flavors, `client` × `env`: `mamaPilauDev` = `com.practise.mamapilau.dev`, "Mama Pilau DEV" | ✅ |
| Icon and splash (Android) | `clients/<id>/logo.png` + `BRAND_PRIMARY` → `gen:clients` → `android/app/src/<flavor>/res` | ✅ |
| Logo inside the app | Asset `flavors:` in the pubspec (Flutter 3.19+) | later |
| Data per tenant | `api_client` sends the tenant; `fake_backend` scopes products by it | step 3 |

`clients/` sits **inside** the app, not at the repo root, because Flutter only
bundles assets from inside the package that declares them.

## 4. Commands

From the repo root:

```
flutter pub get
dart run melos run check:deps
dart run melos run gen:clients     # after changing a logo or BRAND_PRIMARY
dart run melos run analyze
dart run melos run test
```

## 5. Practice steps

Each step has a **Done when** check.

1. ✅ **One app, two clients.** `apps/order_app` with `clients/mama_pilau` and `clients/coast_grill`.
   *Done when:* each has a `client.json`.
2. ✅ **Brand from data.** Colours, title and feature flags come from the client file.
   *Done when:* running with each client file shows different colours, title and menu.
3. **Tenant in the backend.** Give `fake_backend` products per `tenantId`; the
   API client sends the tenant with each request.
   *Done when:* each client sees only its own menu; a test proves client A cannot read client B's products.
4. **Android client flavors.** A `client` dimension next to `env`.
   - ✅ Own `applicationId` and name per client.
   - ✅ Own launcher icon and splash per client, generated by `tools/generate_client_assets.dart`.

   *Done when:* both clients install side by side on one phone with different icons and names.
5. **iOS schemes.** One scheme + xcconfig per client (bundle ID, display name).
   *Done when:* both build in Xcode with the right identity.
6. **Leak check on every client.** Build each client's release APK and search it.
   *Done when:* each APK holds only its own client's name, assets and values.
7. **Add a third client** with config only.
   *Done when:* a new client takes one folder + one flavor entry, no Dart changes.

## 6. Trade-offs

- **Pros:** cheap per client, one bug fix reaches everyone, fast onboarding of new clients.
- **Cons:** every client is on the same release train; heavy per-client customisation turns
  the code into `if (client == ...)` spaghetti; store accounts, signing keys and reviews multiply
  per client (often each client publishes under *their own* developer account).
- **Rule of thumb:** differences in **look and config** → white-label flavors. Differences in
  **features and users** → separate apps from packages (the role-based approach on `role-based-apps`).
