# Maha Pharmacy

A bilingual Arabic and English pharmacy app built with Flutter. Customers can browse medicines, manage their cart, upload prescriptions, and track orders.

![Maha Pharmacy home screen design preview](docs/home-preview.png)

## Download the app

[Get Maha Pharmacy on Google Drive](https://drive.google.com/file/d/1wwZyZEebn-AzFW7hAqUDIM43R3dio1jV/view?usp=drive_link)

## Features

- Arabic and English interface
- Medicine catalog and product details
- Shopping cart and checkout
- Prescription image upload
- Order tracking
- Location-based delivery
- Light and dark themes

## Technology

- Flutter and Dart
- Supabase database, storage, and Edge Functions
- Provider for state management

## Getting started

### Requirements

- Flutter SDK and Dart
- Android Studio, Xcode, or a supported browser
- A Supabase project with the required database and functions

### Run locally

1. Install dependencies with `flutter pub get`.
2. Run the app with your Supabase project URL and public anon key.

```bash
flutter run --dart-define=SUPABASE_URL=YOUR_PROJECT_URL --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Set up the database using the SQL files in `supabase/migrations` and deploy the Edge Functions in `supabase/functions`.

Keep service role keys and Telegram bot tokens on the server.

## More previews

![Alternate home screen design](docs/home-alternate.png)

## Release signing

Release builds need your own keystore; the debug keystore is refused.

```powershell
keytool -genkey -v -keystore android/upload-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
copy android\key.properties.example android\key.properties
```

Fill in `android/key.properties` with the passwords you chose. The keystore and
`key.properties` are git-ignored. Back both up: without them you cannot update an
installed app.

## Pharmacist dashboard preview

The dashboard entry appears in development builds only (`kDebugMode`) and shows
demo data. Its PIN is set at build time and is not a security control.

```bash
flutter run --dart-define=ADMIN_PREVIEW_PIN=your-pin --dart-define=SUPABASE_URL=YOUR_PROJECT_URL --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

## Edge functions

| Function | Who calls it | Credential |
| --- | --- | --- |
| `create-order` | the app | anon key |
| `upload-prescription` | the app | anon key |
| `order-event` | the app | anon key, plus the order number and customer phone, which the server checks |
| `notify-admins` | our own functions only | service role key |
| `telegram-webhook` | Telegram | `TELEGRAM_WEBHOOK_SECRET` |
| `process-notification-queue` | scheduler | service role key or `CRON_SECRET` |

Secrets to set: `SUPABASE_SERVICE_ROLE_KEY`, `TELEGRAM_BOT_TOKEN`,
`TELEGRAM_WEBHOOK_SECRET`, `OWNER_BOOTSTRAP_TOKEN` (a long random value, never
the example from the bot messages).

## Project folders

- `lib/` — App screens, models, and services
- `assets/` — Images used by the app
- `supabase/` — Database migrations and backend functions
- `test/` — Flutter tests
- `docs/` — Design previews

## Tests

```bash
flutter test
```

## Design previews

The `design-previews/` folder contains the original HTML designs, screenshots, and pharmacy brand assets.

## Diagnostic scripts

The Python scripts in `tools/` may submit requests to the configured backend and send notifications. Review them before running against a live project. Set `SUPABASE_ANON_KEY` in your environment when needed.
