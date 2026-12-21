# Clients (white-label)

One folder per client business. **Data only**: no Dart code here, and no
client id or name anywhere in `lib/` or `packages/` (`check:deps` enforces it).

```
clients/<client_id>/client.json   name, tenant, feature flags, colours (public values only)
```

Run a client in an environment by passing **two** files: the environment
(where) and the client (who):

```
flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/dev.json --dart-define-from-file=clients/mama_pilau/client.json
```

Without a client file the app runs as the built-in `demo` client.

## Adding a client

1. Copy a folder, rename it to the new client id.
2. Change the values in `client.json` (`CLIENT_ID` must match the folder name).
3. Run it with the command above. No Dart changes.

## Keys

| Key | Meaning |
|---|---|
| `CLIENT_ID` | Stable id, same as the folder name |
| `CLIENT_NAME` | App title |
| `TENANT_ID` | Sent to the backend, which scopes all data by it |
| `CLIENT_FEATURES` | Comma-separated optional features, e.g. `order_tracking` |
| `BRAND_*` | Seven colours as `#RRGGBB`, read by `AppColors.fromBrand` |
