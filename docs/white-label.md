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

## 3. How it works in Flutter (the plan)

The idea: **code is shared, brand is data.** Nothing client-specific is
hard-coded in Dart.

```
clients/
├── mama_pilau/                 a fake client
│   ├── config.json             name, apiBaseUrl, tenantId, feature flags (public values only)
│   ├── brand.json              colours (fed into AppColors)
│   └── assets/                 logo, splash, launcher icons
└── coast_grill/                another fake client
    └── ...
```

| Piece | How |
|---|---|
| Colours | Read `brand.json` into the existing `AppColors` ThemeExtension. The design system already works this way (`lib/brand/` on `role-based-apps`). |
| Name, API URL, tenant, flags | `flutter run --flavor mama_pilau --dart-define-from-file=clients/mama_pilau/config.json` |
| App ID / store identity | Android `productFlavors` (`com.practise.mamapilau`, `com.practise.coastgrill`); iOS schemes + xcconfig per client |
| Logo, icons, splash | Per-flavor asset folders (`android/app/src/<flavor>/res`), `flutter_launcher_icons` / `flutter_native_splash` per flavor |
| Feature on/off per client | Flags in `config.json`, checked by the app shell (e.g. `loyaltyEnabled`). Keep it small: big differences belong in separate packages. |
| Data separation | Backend scopes everything by `tenantId`; the app never filters other clients' data itself (same rule as role security on `role-based-apps`) |
| Environments | Two flavor dimensions: `client` × `env` (e.g. `mamaPilauDev`, `coastGrillProd`) |

## 4. Practice steps (to build)

Each step has a **Done when** check, like `roadmap.md`.

1. **Pick the app.** Make `customer_app` white-label for two fake restaurants.
   *Done when:* `clients/mama_pilau` and `clients/coast_grill` exist with `config.json` + `brand.json`.
2. **Brand from data.** Load colours and app name from config instead of `lib/brand/`.
   *Done when:* running with each config shows different colours and title.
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
