# EmergenC brand assets

The supplied traced mark combines a location pin (nearby care), a medical cross
and ECG (emergency response), and cupped hands (care and support).

## Palette

| Token | Hex | Use |
| --- | --- | --- |
| Bright emerald | `#3ABD5E` | Icon gradient start |
| Deep emerald | `#0D8B3C` | Icon gradient end, wordmark |
| White | `#FFFFFF` | Pin, hands, ECG |
| Off-white | `#F4F8F4` | Light backgrounds |

The app UI still uses its own emerald tokens (`#0E7A3E` / `#064E28`) and lime
accent (`#C5E063`); the icon keeps the supplied traced gradient.

## Files

- `emergenc_app_icon.svg` — the supplied rounded app icon, used as the Android
  legacy launcher icon and as the icon in the horizontal lockups
- `emergenc_app_icon_square.svg` — opaque square version for iOS/store artwork
- `emergenc_app_icon.png` / `emergenc_app_icon_square.png` — 1024 px exports
- `emergenc_logo_light.svg` / `.png` — icon + wordmark for light backgrounds
- `emergenc_logo_dark.svg` / `.png` — icon + wordmark for dark backgrounds
- `emergenc_mark.svg` / `.png` — white pin-and-hands mark for dark backgrounds
- `emergenc_brand_board.png` — visual overview of the system

## Where the app uses it

- Android launcher: the rounded PNGs in `android/app/src/main/res/mipmap-*`
- Android 12+ launch screen: the system uses the launcher icon automatically
- iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

The Flutter splash keeps the original outlined pin artwork from the supplied
Figma asset pack. The traced icon is the launcher/brand icon.
