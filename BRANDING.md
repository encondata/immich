# Branding (this fork)

This fork changes only Immich's logo and brand marks. Everything else stays as
upstream (`immich-app/immich`) has it, so new releases merge in cleanly:

```bash
git fetch upstream
git merge upstream/main
```

Branding work lives on the `custom-branding` branch. Whenever possible we
**replace a file in place** (same path, same name, same pixel size) rather than
editing code, so a merge from upstream only conflicts if upstream changes that
same image.

## What to supply

| Artwork | Format | Used for |
|---|---|---|
| **Logo mark** (the symbol alone) | SVG, square viewBox | web favicon, web logo, mobile in-app logo |
| **Logo mark, app icon** | PNG, 1024×1024 or larger, square, no transparency at the edges you want filled | iOS/Android app icons, PWA icons, Apple touch icon |
| **Logo mark, padded for Android** | PNG, 1024×1024, transparent, mark inside the centre ~66% | Android adaptive-icon foreground (Android crops the outer third) |
| **Inline logo** (mark + name, side by side), light and dark | SVG | web top bar, shared-link pages, mobile app bar |
| **Stacked logo** (mark above name), light and dark | SVG | optional, used by the docs site only |
| **Wordmark** (name only), light and dark | PNG, ~2600×650 | mobile splash and menu |
| **Monochrome mark** | SVG or PNG, white on transparent | Android notification icon and Android 13 themed icon |

"Light" means artwork for a light background (dark ink). "Dark" means artwork
for a dark background.

From the SVG and the 1024 PNG alone we can generate everything else. The
separate light, dark, inline and monochrome versions are only needed if they
look different from the plain mark.

## Where each logo lives

### Web app (`web/`)

| File | Size | Used for |
|---|---|---|
| `web/static/favicon.ico` | 48×48 | browser tab icon (`web/src/app.html`) |
| `web/static/icon.svg` | vector | browser tab icon, modern browsers (`app.html`) |
| `web/static/apple-icon-180.png` | 180×180 | iOS "Add to Home Screen" icon (`app.html`) |
| `web/static/manifest-icon-192.maskable.png` | 192×192 | installed PWA icon (`manifest.json`), maskable: keep the mark in the centre 80% |
| `web/static/manifest-icon-512.maskable.png` | 512×512 | installed PWA icon and splash (`manifest.json`) |
| `web/static/manifest.json` | — | PWA `name` / `short_name` ("Immich"), only if you rename the app |

**In-app logos come from a package, not this repo.** The top bar, login page,
onboarding, shared-link pages, error page and upload overlay all use `<Logo>` or
`immichLogo` from the `@immich/ui` npm package, which bundles its own SVGs
(`immich-logo.svg`, `immich-logo-inline-light.svg`,
`immich-logo-inline-dark.svg`, plus stacked and FUTO variants). The places that
use them:

- `web/src/lib/components/shared-components/navigation-bar/NavigationBar.svelte`: top bar (inline/icon)
- `web/src/lib/components/layouts/AuthPageLayout.svelte`: login backdrop (`immichLogo`)
- `web/src/routes/auth/onboarding/OnboardingHello.svelte`, `web/src/routes/auth/passkey/+page.svelte`: big icon
- `web/src/lib/components/pages/SharedLinkPage.svelte`, `album-page/AlbumViewer.svelte`, `share-page/IndividualSharedViewer.svelte`: shared links
- `web/src/routes/ErrorLayout.svelte`, `web/src/routes/(user)/DragAndDropUploadOverlay.svelte`
- `web/src/lib/components/shared-components/side-bar/PurchaseInfo.svelte`, `web/src/routes/(user)/buy/SupporterBadge.svelte`

Plan: rather than edit those ~12 Svelte files (each a possible merge conflict),
put our SVGs in a new `web/src/lib/branding/` folder and add one small Vite
plugin in `web/vite.config.ts` that sends `@immich/ui`'s logo imports to our
files. That is one small edit to one upstream file.

### Server: email templates (`server/src/emails/components/`)

| File | Used for |
|---|---|
| `immich.layout.tsx` (line ~53) | header logo of every email; loads `https://immich.app/img/immich-logo-inline-light.png` from the internet |
| `futo.layout.tsx` (line ~53) | same, FUTO-branded variant |
| `footer.template.tsx` | app-store badges and "Immich project" link, from immich.app |

Emails load the logo from a URL, not from a file, so to rebrand them the inline
PNG must be hosted somewhere public (for example your own instance's web
`static/` folder, or any public URL) and the `src=` changed to point at it.

### Mobile app (`mobile/`)

**Source images** in `mobile/assets/`, used directly by the Flutter code:

| File | Size | Used for |
|---|---|---|
| `immich-logo.png` | 2366×2318 | in-app logo (`lib/widgets/common/immich_logo.dart`, splash screen, login spinner, profile menu) and Android launcher source |
| `immich-logo.svg` | vector | master copy of the mark |
| `immich-logo-inline-light.svg` / `-dark.svg` (+ `.png`) | 3038×742 | app bar title (`lib/widgets/common/immich_sliver_app_bar.dart`) |
| `immich-text-light.png` / `-dark.png` | 2587×645 | wordmark on splash and menu (`immich_title_text.dart`, `app_bar_dialog.dart`) |
| `immich-logo-w-bg.png` | 2366×2318 | iOS app icon source (`pubspec.yaml` → `flutter_launcher_icons`) |
| `immich-logo-android-adaptive-icon.png` | 324×324 | Android adaptive-icon foreground source (`pubspec.yaml`) |
| `immich-logo-w-bg-android.png` | 3072×3072 | Android icon with background (store listing) |
| `immich-splash.png` | 320×320 | launch splash (`flutter_native_splash.yaml`) |
| `immich-splash-android12.png` | 1152×1152 | Android 12+ launch splash (`flutter_native_splash.yaml`) |
| `immich-logo.json` | — | animated logo (Lottie), not used by the app code |

**Generated platform icons.** These are produced from the sources above by
`dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`
(run inside `mobile/`); replace the sources, then regenerate:

- iOS: `mobile/ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png` (16–1024 px) and `LaunchImage.imageset/LaunchImage*.png`
- Android launcher: `mobile/android/app/src/main/res/mipmap-*/ic_launcher.png`
- Android splash: `mobile/android/app/src/main/res/drawable*/splash.png`, `android12splash.png`, `background.png`

**Hand-made Android files** (not generated; redraw by hand):

- `mobile/android/app/src/main/res/drawable/ic_launcher_foreground.xml`: vector adaptive-icon foreground (the coloured mark as Android path data), used by `mipmap-anydpi-v26/ic_launcher.xml`
- `mobile/android/app/src/main/res/drawable/ic_launcher_monochrome.xml`: Android 13 themed icon
- `mobile/android/app/src/main/res/drawable-*/notification_icon.png`: status-bar notification icon, white on transparent (24–96 px)
- Store listing icons: `mobile/android/fastlane/metadata/android/en-US/images/icon.png`, `mobile/android/metadata/en-US/images/icon.png`

You only need the mobile part if you build your own mobile app. The stock
Immich app from the app stores works with a rebranded server, but it keeps the
Immich logo.

### Design source files (`design/`)

`immich-logo.svg/.png`, `immich-logo-inline-{light,dark}.svg/.png`,
`immich-logo-stacked-{light,dark}.svg/.png`, `immich-text-{light,dark}.png`:
master artwork for the brand. The app does not load these; replace them so the
repo's masters match what ships.

### Docs site (`docs/static/img/`): left alone

`favicon.ico`, `favicon.png`, `color-logo.png`, `immich-logo*.svg/png`,
`logomark-*.svg`: branding for the immich.app documentation website. A
self-hosted instance does not serve these, so this fork leaves them as they are.

## Deploying the rebranded web app

The official Docker image (`ghcr.io/immich-app/immich-server`) has the stock
web app built in. To see your logo on your instance, build the server image
from this fork (`server/Dockerfile`, build context = repo root) and point your
`docker-compose.yml` at that image instead of the official one.
