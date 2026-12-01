# PDF Market — Flutter Starter

This is a starter scaffold, not a production-ready marketplace or a tested APK.

## Run locally
Install Flutter SDK, Android Studio/Android SDK, and enable USB debugging or use an emulator.

```bash
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY
```

Build:
```bash
flutter build apk --release --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY
```

## Supabase notes
- The app currently uses `products`, `purchases`, and `profiles` tables. Adjust column names to exactly match your SQL schema.
- For customer catalogue access, prefer a safe public view that does NOT expose `full_pdf_path` or private storage paths.
- Keep Row Level Security enabled and test customer/admin access separately.
- Never put Supabase secret/service-role keys or Razorpay secret keys in Flutter or GitHub.
- Configure private PDF storage and issue short-lived signed download URLs only after checking purchase ownership on the server.

## Not production complete
This scaffold does not yet implement admin CRUD screens, secure payment checkout/webhooks, PDF upload, signed downloads, coupon redemption, wishlist, notifications, or complete schema-specific mapping. Payment status must only be trusted after server-side provider verification (captured status, amount, currency, ownership, idempotency and webhook handling).

## GitHub upload
Keep the repository private. Upload the extracted project folder contents (not the ZIP itself) using GitHub's web upload, or use GitHub Codespaces/another development environment.
