# Fatla

Fatla (فتلة) is an Android app for customers and tailors to manage sewing and alteration orders. Both roles use the same app, backed by Supabase project `vbtceiefakqgocvdanya`. The app opens in customer mode. Tapping the **My Orders** title five times within five seconds opens the tailor sign-in screen.

## Website

The Arabic landing page is in [`docs/`](docs) and is ready for GitHub Pages at `https://mo7amed-fawzy.github.io/Fatla/`. In repository **Settings → Pages**, select **Deploy from a branch**, **main**, and **/docs** to enable it. The page introduces the Android app and links to the [official GitHub Releases page](https://github.com/Mo7amed-fawzy/Fatla/releases) for downloads. Orders are managed in the Android app, not in the browser. Serve `docs/` with any static file server for a local preview; no build step is needed.

## How the app works

- Customers do not enter a username or password. Supabase creates an anonymous identity for each installation, followed by a sequential customer number and default name. Customers can view and edit their name in **Settings**.
- A customer can have one open order with up to 30 garments or alteration items. Each item has a type, description, and one optional photo. Photos are progressively compressed to 500 KB or less before upload; the storage bucket rejects larger files. A second order can be created only after the first is closed.
- Photos are stored in a private bucket. Customers use local copies or download photos when opening them. The tailor downloads photos during a refresh to keep the local archive complete.
- Orders are stored locally in SQLite. **Refresh Orders** fetches changes from Supabase on demand; there is no realtime subscription or periodic polling.
- **Update App** on both the customer and tailor screens checks the latest public [GitHub Release](https://github.com/Mo7amed-fawzy/Fatla/releases). If a newer release has an APK, the app offers a browser download. The eye icon on the tailor sign-in screen toggles password visibility.
- The tailor signs in with the username **ريمون** and the tailor account password in Supabase. The account email is used internally. A separate Supabase session preserves the customer's identity on the same device. The **All Orders**, **Ready for Pickup**, and **Customers** dashboard cards are interactive. Each item can be marked complete; the order section shows a check mark when all its items are complete. Refreshing stores customer orders and photos locally before a status change. After delivery, the tailor can permanently delete an order and its photos from both sides after confirmation. An order closed by a customer can be removed from the tailor's local archive. The tailor remains signed in until choosing **Sign Out** in settings and confirming.
- Light and dark themes are available in settings. The app icon and animated splash use the needle and thread brand image.
- Once the tailor saves an order locally and marks it **Delivered**, the customer can **Close Order**. This removes the order and its photos from Supabase. The tailor's local archive retains the order until the tailor deletes it. Removing the app or its data removes that archive.
- Customer identity belongs to the app installation. In this version, customers cannot recover orders using only their name and number after deleting the app or changing phones. The tailor can still see older orders.

## Supabase setup

1. Create the tailor account in **Authentication → Users** with email `f65771969@gmail.com` and a private password.
2. Enable **Authentication → Sign In / Providers → Anonymous → Allow anonymous sign-ins**. Customers do not enter credentials.
3. Run the SQL files in order: [`fatla_setup.sql`](supabase/fatla_setup.sql), [`customer_profiles.sql`](supabase/customer_profiles.sql), [`order_photos_archive.sql`](supabase/order_photos_archive.sql), [`order_items_500kb.sql`](supabase/order_items_500kb.sql), and [`tailor_delete_delivered_orders.sql`](supabase/tailor_delete_delivered_orders.sql). The last file grants the tailor permission to delete delivered orders and their photos. The Management API script below is an alternative.
4. The public publishable key is in [`supabase_config.dart`](lib/src/supabase_config.dart). Never put a secret key or `service_role` key in the app.

All five SQL files, including `fatla_tailor_delete_delivered_orders`, have been applied to the Supabase project and verified against its migration history. Anonymous sign-ins were enabled. Customer mode opened on an emulator without sign-in, and customer number `1` appeared in Settings.

### Managing migrations through the Management API

Create a [scoped personal access token](https://supabase.com/dashboard/account/tokens) for project `vbtceiefakqgocvdanya` only. Grant **Migrations: Read-write** and leave all other permissions at **None**. Do not send the token in chat or commit it.

Store it in `~/.local/share/fatla-secrets/.env.supabase.local` as `SUPABASE_ACCESS_TOKEN=...`. Set directory permissions to `0700` and file permissions to `0600`. Set `FATLA_TOKEN_FILE` to use another path.

```bash
node tool/supabase_setup.mjs check
node tool/supabase_setup.mjs apply
```

`check` only reads migration history. `apply` runs missing files in order and verifies the history. The script does not print the token.

## Run and build

```bash
flutter pub get
flutter run
flutter build apk --release
```

The current version is `1.4.0+6`. Local APKs in `release/` are excluded from Git. The Android application ID is `com.fatla.fatla.customer`. The archive from the older, separate tailor app stays in that app's data and does not automatically transfer to the unified app. The current Gradle configuration signs APKs with the local development key. To install an update over the existing app while retaining data, use the same signing certificate and a higher version code.

To publish a GitHub update, push the release source, create a public Release with a tag matching `pubspec.yaml` (for example `v1.4.0+6`), and attach `build/app/outputs/flutter-apk/app-release.apk`. The app checks the latest public Release for an attached `.apk`. If the repository is renamed or made private, update the in-app release URL before building.

`node tool/publish_github_release.mjs` can push and publish in one flow. It needs a GitHub fine-grained personal access token scoped to `Mo7amed-fawzy/Fatla` with **Contents: Read and write**. Store it outside the repository at `~/.local/share/fatla-secrets/.env.github.local` as `GITHUB_TOKEN=...`, with directory permissions `0700` and file permissions `0600`. The script pushes `main`, creates a draft Release, uploads and verifies the APK, then publishes it. Tools do not print or commit the token.

## Verification

```bash
flutter analyze
flutter test
```

Full end-to-end verification needs two test customers on separate devices. Confirm that each sees only their own order, enter tailor mode through the hidden gesture, check both names and numbers, change an order status, then tap **Refresh Orders** in customer mode.

## Current status

- All five database files have been applied to Supabase, and the tailor account has its required role.
- Customers need no password or SMS; the tailor uses a separate account.
- Customer recovery after deleting the app or changing devices is not implemented.
- Local `flutter analyze` and Flutter tests have passed, including local database migration, the five-tap tailor entry, and returning from tailor mode. Uploading a real photo, changing status, and deleting an order still need testing on two physical devices.
- The app has no payments or licensing.
