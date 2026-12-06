# KOOLBOX Asset Synchronization Report

## Repository preflight

- Branch: `arena/8b95b73c-koolbox-final`
- Commit: `98940c9` — `Harden Koolbox apps and backend flows`
- Initial working tree: clean
- No existing owner changes were discarded.

## Replacements performed

The Customer assets were used only for confirmed shared visual purposes. Restaurant- and Driver-specific artwork was preserved.

| Old asset location/purpose | Approved replacement | Application | Before dimensions | After dimensions | Format |
|---|---|---|---:|---:|---|
| `restaurant/assets/images/account_successfully_created.png` | Customer `images/account_successfully_created.png` | Restaurant | 560x560 | 560x560 | PNG |
| `restaurant/assets/images/ig_flutterwave.png` | Customer `images/ig_flutterwave.png` | Restaurant | 214x34 | 97x80 | PNG |
| `restaurant/assets/images/ig_marcadopago.png` | Customer `images/ig_marcadopago.png` | Restaurant | 205x52 | 97x68 | PNG |
| `restaurant/assets/images/ig_payfast.png` | Customer `images/ig_payfast.png` | Restaurant | 161x50 | 145x46 | PNG |
| `restaurant/assets/images/ig_paypal.png` | Customer `images/ig_paypal.png` | Restaurant | 154x41 | 90x96 | PNG |
| `restaurant/assets/images/ig_paystack.png` | Customer `images/ig_paystack.png` | Restaurant | 207x37 | 97x96 | PNG |
| `restaurant/assets/images/ig_razorpay.png` | Customer `images/ig_razorpay.png` | Restaurant | 96x113 | 97x113 | PNG |
| `restaurant/assets/images/ig_stripe.png` | Customer `images/ig_stripe.png` | Restaurant | 116x49 | 116x49 | PNG |
| `restaurant/assets/images/landing_page.png` | Customer `images/landing_page.png` | Restaurant | 1560x3376 | 1560x3376 | PNG |
| `restaurant/assets/images/wallet_card.png` | Customer `images/wallet_card.png` | Restaurant | 1432x728 | 1432x728 | PNG |
| `restaurant/assets/images/user_placeholder.png` | Customer `images/user_place_holder.png` | Restaurant | 360x360 | 336x336 | PNG |
| `driver/assets/images/account_successfully_created.png` | Customer `images/account_successfully_created.png` | Driver | 140x140 | 560x560 | PNG |
| `driver/assets/images/ig_flutterwave.png` | Customer `images/ig_flutterwave.png` | Driver | 214x34 | 97x80 | PNG |
| `driver/assets/images/ig_marcadopago.png` | Customer `images/ig_marcadopago.png` | Driver | 205x52 | 97x68 | PNG |
| `driver/assets/images/ig_payfast.png` | Customer `images/ig_payfast.png` | Driver | 161x50 | 145x46 | PNG |
| `driver/assets/images/ig_paypal.png` | Customer `images/ig_paypal.png` | Driver | 154x41 | 90x96 | PNG |
| `driver/assets/images/ig_paystack.png` | Customer `images/ig_paystack.png` | Driver | 207x37 | 97x96 | PNG |
| `driver/assets/images/ig_razorpay.png` | Customer `images/ig_razorpay.png` | Driver | 198x42 | 97x113 | PNG |
| `driver/assets/images/ig_stripe.png` | Customer `images/ig_stripe.png` | Driver | 116x49 | 116x49 | PNG |
| `driver/assets/images/landing_page.png` | Customer `images/landing_page.png` | Driver | 1560x3376 | 1560x3376 | PNG |
| `driver/assets/images/wallet_card.png` | Customer `images/wallet_card.png` | Driver | 358x182 | 1432x728 | PNG |
| `driver/assets/images/user_placeholder.png` | Customer `images/user_place_holder.png` | Driver | 360x360 | 336x336 | PNG |

## Platform identity

The Android `mipmap-xxxhdpi/ic_launcher.png` assets are distinct:

- Customer SHA-256 prefix: `9054B93AD67140D5390287CDBC128FBD19968AD26158EAE14466A058D367A62A`
- Restaurant SHA-256 prefix: `A4ED8349FFB89153986945E68C15293BE58C6B1A680DF1850DB057A4169187`
- Driver SHA-256 prefix: `4AE30C3838F9C02D0A726E6833F8937A5F6B3D4336DA45FD7652873B740`

The three apps retain separate launcher identities. Full iOS and Android icon inventories were inspected, but no automatic replacement was performed without an exact approved source identity.

## Asset references

Existing filenames were preserved. No obsolete files were deleted. `pubspec.yaml` declarations already include the relevant asset directories for each app.

## Assets requiring owner input

- No missing shared replacement could be conclusively identified beyond the mapped equivalents.
- Any app-specific icon/splash artwork that differs from the current approved originals requires owner confirmation before replacement.
- Customer, Restaurant, and Driver APK icon catalogs should receive a final visual owner review, but no owner artwork was overwritten outside the shared asset list above.

