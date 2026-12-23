# Clients (white-label)

One folder per client business. **Data only**: no Dart code here, and no
client id or name anywhere in `lib/` or `packages/` (`check:deps` enforces it).

```
clients/<client_id>/client.json   name, tenant, feature flags, colours (public values only)
clients/<client_id>/logo.png      1024x1024, transparent background: becomes the icon and splash
```

Run a client in an environment by passing **two** files: the environment
(where) and the client (who):

```
flutter run --flavor mamaPilauDev -t lib/main_dev.dart --dart-define-from-file=config/dev.json --dart-define-from-file=clients/mama_pilau/client.json
```

The flavor (`<client><Env>`) and `client.json` must be for the same client;
nothing checks this yet. Plain `flutter run` starts the built-in `demo` client.

## Adding a client

1. Copy a folder, rename it to the new client id.
2. Change the values in `client.json` (`CLIENT_ID` must match the folder name).
3. Add a `client` flavor in `android/app/build.gradle.kts` (app ID and name).
4. Replace `logo.png`, then generate the Android icon and splash (from the repo root):
   `dart run melos run gen:clients`
5. Run it with the command above. No Dart changes.

Run `gen:clients` again whenever `logo.png` or `BRAND_PRIMARY` changes. CI fails
if the generated files are out of date (`check:clients`).

## Keys

| Key | Meaning |
|---|---|
| `CLIENT_ID` | Stable id, same as the folder name |
| `CLIENT_NAME` | App title |
| `TENANT_ID` | Sent to the backend, which scopes all data by it |
| `CLIENT_FEATURES` | Comma-separated optional features, e.g. `order_tracking` |
| `BRAND_*` | Seven colours as `#RRGGBB`, read by `AppColors.fromBrand` |
