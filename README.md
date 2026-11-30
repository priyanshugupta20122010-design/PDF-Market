# PDF Market — Flutter + Supabase

This is a starter project for an Android PDF marketplace with customer and admin areas.

## Included
- Email/password Supabase Auth
- Catalogue, category filters, search and product details
- Customer library screen
- Admin dashboard overview
- Supabase Edge Function for purchase-gated signed PDF URLs
- Razorpay signature verification Edge Function scaffold
- SQL hardening migration

## 1. Requirements
- Flutter stable, Android Studio / Android SDK
- Supabase project
- Razorpay account and test keys

## 2. Database and Storage
1. In Supabase SQL Editor, run the SQL schema supplied by you.
2. Then run `supabase/migrations/001_pdf_market.sql`.
3. Create Storage buckets:
   - `paid-pdfs`: PRIVATE. Store original paid PDFs here.
   - `preview-pdfs`: PUBLIC. Only watermarked/sample previews.
   - `covers`: PUBLIC. Product cover images.
4. Do not put service-role keys or Razorpay secret keys in the Flutter app.

## 3. Run Flutter
```bash
flutter pub get
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

## 4. Edge Functions
Set secrets:
```bash
supabase secrets set SUPABASE_URL=https://YOUR_PROJECT.supabase.co
supabase secrets set SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
supabase secrets set SUPABASE_SERVICE_ROLE_KEY=YOUR_SERVICE_ROLE_KEY
supabase secrets set RAZORPAY_KEY_ID=YOUR_RAZORPAY_KEY_ID
supabase secrets set RAZORPAY_KEY_SECRET=YOUR_RAZORPAY_KEY_SECRET
```
Deploy:
```bash
supabase functions deploy create-download-link
supabase functions deploy razorpay-verify
```

## Important payment integration note
The provided `razorpay-verify` function is a verification scaffold, not a complete production checkout. A secure production flow must:
1. Create the Razorpay order on the server using the secret key.
2. Save the server-created Razorpay order ID and expected amount in `orders`.
3. Open Razorpay Checkout in Flutter using the public Key ID.
4. Verify the signature server-side.
5. Fetch payment details from Razorpay server-to-server and confirm `captured`, currency INR, and exact amount before marking the order paid and creating `purchases`.
Never trust an amount or product ID sent by the mobile client.
Also configure Razorpay webhook signature verification and idempotency before launch.

## Admin setup
After signing up your own account, promote it once from the Supabase SQL Editor:
```sql
UPDATE public.profiles SET role='admin' WHERE email='YOUR_ADMIN_EMAIL';
```
Never expose an admin promotion screen in the app. Admin role must be assigned only by trusted SQL/server-side tooling.

## Current starter limitations
- Admin dashboard currently shows counts; full product upload/edit, category CRUD, coupon CRUD, order management and broadcast notification UI are the next implementation phase.
- Product checkout UI and preview PDF viewer are not wired yet.
- Free PDF claiming needs a server-side RPC/Edge Function that checks `is_free=true` and creates a purchase safely.
- The library screen lists owned PDFs; signed download is available from product details.
- Add Android internet permission if missing (usually included by Flutter template).

## Before publishing
- Test RLS as anon, customer, blocked customer and admin.
- Add privacy policy, terms, refund policy and contact details.
- Configure email confirmation, password reset, abuse/rate limits and backups.
- Verify all Razorpay payments against Razorpay API and webhook events.
