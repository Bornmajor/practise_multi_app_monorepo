# Summary: what to know as a developer

The most important ideas from both tracks of this repo. Details are on each branch:
[`role-based-apps`](https://github.com/Bornmajor/practise_multi_app_monorepo/tree/role-based-apps) and
[`white-label-apps`](https://github.com/Bornmajor/practise_multi_app_monorepo/tree/white-label-apps).

## The one idea behind both

**Write shared code once, and control exactly what goes into each app.** The two
approaches differ in what makes the apps different:

| | Role-based | White-label |
|---|---|---|
| **For** | Different users of one business | The same app sold to many businesses |
| **Example** | Uber and Uber Driver | One ordering app for many restaurants |
| **What differs** | Code: which features are included | Data: name, colours, icon, tenant |
| **App folders** | One per role | One, with a flavor per client |
| **Adding an app** | New app folder, pick packages | New client folder and a flavor |
| **Main risk** | Admin code inside the customer app | Client A's data inside client B's app |

## What applies to both

1. **Dependencies point one way:** app → shell → features → data and UI →
   foundation. Features never import each other; the app connects them.
2. **What ends up in a build:** imports decide the Dart code. The pubspec decides
   plugins, permissions and assets, even if you never import them.
3. **The backend is the real security.** Hiding a button protects nothing, and
   anything inside an app can be extracted, so never put secrets there.
4. **Rules need automatic checks.** Here they run in CI, because people forget.

## Role-based essentials

- Each app is thin: it picks features and connects them.
- Each app's `pubspec.yaml` is the gate for what it may contain.
- The server checks the user's role on every request.

## White-label essentials

- **Clients are data.** Never write `if (client == ...)`.
- **A build has two halves:** the flavor sets what the phone sees (app ID, name,
  icon, splash), and `client.json` sets what Flutter uses (colours, features,
  tenant). They must be for the same client.
- **The server keeps each client's data separate**, using the signed-in user's
  tenant. (Not built yet in this repo.)
- **The hard part at scale is releasing:** 20 clients means 20 builds, signings
  and store reviews.

## Which one to choose

- Different users with different screens → **role-based**
- Same screens with a different brand → **white-label**
- Only one app → **neither**; a monorepo adds work you don't need yet

## Test your understanding

1. **Explain it out loud** without notes. Likely questions:
   [interview notes](https://github.com/Bornmajor/practise_multi_app_monorepo/blob/role-based-apps/docs/interview-notes.md).
2. **Add a third client yourself** on `white-label-apps`, following
   [clients/README.md](https://github.com/Bornmajor/practise_multi_app_monorepo/blob/white-label-apps/apps/order_app/clients/README.md).
   If you need no Dart changes, the architecture works.
3. **Break a rule on purpose** on either branch: make one feature depend on
   another, run `dart run melos run check:deps`, and read the error.
