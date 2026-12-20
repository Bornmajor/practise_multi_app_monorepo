# White-label apps (practice track)

> Branch: `white-label-apps`. The role-based project (branch `role-based-apps`) is **role-based
> apps on one platform**: customer / courier / admin, different features, one
> backend. This branch practises the *other* common multi-app pattern:
> **white-label**.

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

## 3. How it works in Flutter

The idea: **code is shared, brand is data.** Nothing client-specific is
hard-coded in Dart: no client file in `lib/`, no `main_<client>.dart`, no
`if (client == ...)`.

### Code organization (steps 1–2 done)

```
apps/customer_app/
├── clients/                      one folder per client: DATA ONLY
│   ├── README.md                 keys and how to add a client
│   ├── mama_pilau/client.json    name, tenantId, feature flags, colours (public values only)
│   └── coast_grill/client.json
├── config/                       dev / staging / prod: WHERE (server URL)
└── lib/
    ├── main_dev|staging|prod.dart    one per ENVIRONMENT, never per client
    ├── app.dart                  title + colours from ClientConfig
    ├── brand/customer_colors.dart    default look when no client file is given
    └── navigation/home_menu.dart     hides optional features per client
packages/foundation/core/         ClientConfig, ClientBrand, ClientFeatures (pure Dart)
packages/ui/design_system/        AppColors.fromBrand: hex → colours (knows no clients)
tools/check_dependencies.dart     fails if any client id, name or tenant appears in Dart code
```

Why `clients/` sits **inside** the app and not at the repo root: Flutter only
bundles assets from inside the package that declares them, so client logos
must live under `apps/customer_app/`. It also shows that only the customer app
is white-label.

### How a client's values get into a build

Two files per build: the environment says *where*, the client says *who*.

```
flutter run --flavor dev -t lib/main_dev.dart \
  --dart-define-from-file=config/dev.json \
  --dart-define-from-file=clients/mama_pilau/client.json
```

`ClientConfig.fromDefines()` reads them as **compile-time constants**, so a
build holds only its own client. Verified: the mama_pilau release APK contains
"Mama Pilau" and no "Coast Grill" / `coast_grill` / `tenant_coast_grill`.
(Never load all clients' JSON at runtime: every app would ship every client.)

Without a client file the app runs as the built-in `demo` client.

| Piece | How |
|---|---|
| Colours | `BRAND_*` hex values → `AppColors.fromBrand` ✅ |
| Name, tenant, flags | `CLIENT_NAME`, `TENANT_ID`, `CLIENT_FEATURES` → `ClientConfig` ✅ |
| Feature on/off per client | `client.has(ClientFeatures.orderTracking)` in the home menu ✅. Hidden is not removed: the backend must refuse it too. Keep flags few: big differences belong in separate packages. |
| Leak guard | `check:deps` fails if a client value appears in any `.dart` file, or if `CLIENT_ID` ≠ folder name ✅ |
| App ID / store identity | Android `productFlavors` (`com.practise.mamapilau`, `com.practise.coastgrill`); iOS schemes + xcconfig per client |
| Logo, icons, splash | `android/app/src/<flavor>/res` for icons; in-app logo via asset `flavors:` in the pubspec (Flutter 3.19+) |
| Data separation | Backend scopes everything by `tenantId`, taken from the signed-in token; the app never filters other clients' data itself |
| Environments | Two flavor dimensions: `client` × `env` (e.g. `mamaPilauDev`, `coastGrillProd`) |

## 4. Practice steps (to build)

Each step has a **Done when** check, like `roadmap.md`.

1. ✅ **Pick the app.** Make `customer_app` white-label for two fake restaurants.
   *Done when:* `clients/mama_pilau` and `clients/coast_grill` exist with a `client.json`.
2. ✅ **Brand from data.** Load colours and app name from the client file instead of `lib/brand/`.
   *Done when:* running with each client file shows different colours and title.
3. **Tenant in the backend.** Give `fake_backend` products per `tenantId`; the
   API client sends the tenant with each request.
   *Done when:* each client sees only its own menu; a test proves client A cannot read client B's products.
4. **Android flavors.** One `productFlavor` per client with its own `applicationId` and launcher icon.
   *Done when:* both apps install side by side on one phone with different icons and names.
5. **iOS schemes.** One scheme + xcconfig per client (bundle ID, display name).
   *Done when:* both build in Xcode with the right identity.
6. **Leak check.** Like the geolocator experiment on `role-based-apps`: build release APKs and confirm
   client A's logo, name and config are **not** inside client B's APK.
   *Done when:* searching each APK finds only its own client's assets and values.
7. **Add a third client** with config only, no Dart changes.
   *Done when:* a new client takes one folder + one flavor entry. That is the payoff.

## 5. Trade-offs

- **Pros:** cheap per client, one bug fix reaches everyone, fast onboarding of new clients.
- **Cons:** every client is on the same release train; heavy per-client customisation turns
  the code into `if (client == ...)` spaghetti; store accounts, signing keys and reviews multiply
  per client (often each client publishes under *their own* developer account).
- **Rule of thumb:** differences in **look and config** → white-label flavors. Differences in
  **features and users** → separate apps from packages (the role-based approach on `role-based-apps`).
