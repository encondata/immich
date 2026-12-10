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

## Status

| Area | State |
|---|---|
| Web app (favicons, PWA icons, in-app logos) | **Done**: HackSpaceLabs logo |
| Server emails | Still Immich: needs the logo hosted at a public URL (see below) |
| Mobile app | Still Immich: only matters if you build your own app (see below) |
| `design/`, docs site | Left as upstream on purpose |

## Source artwork

`branding/hsl-logo.svg` is the master: the HackSpaceLabs inline logo in vector form
(the "H" mark plus the "HACKSPACELABS / BUILD • EXPLORE • CONNECT" wordmark). It is
the same artwork as the PNGs in `~/Developer/Common_Elements`
(`hsl-logo-full-transparent.png`, `hsl-h-transparent.png`).

Every web logo file is generated from it:

```bash
python3 branding/generate.py   # needs rsvg-convert (brew install librsvg) and macOS sips
```

To change the logo later, replace `branding/hsl-logo.svg` and rerun the script.
The script expects the SVG's first `<g>` to be the mark (in the box 0,0 to
1000,934) and the wordmark to be `<g fill="#01355D">`. A logo with a different
layout needs those values updated in `generate.py`.

## Where each logo lives

### Web app (`web/`): done

Replaced in place (same name and size as upstream):

| File | Size | Used for | Generated as |
|---|---|---|---|
| `web/static/favicon.ico` | 48×48 | browser tab icon (`web/src/app.html`) | mark, transparent |
| `web/static/icon.svg` | vector | browser tab icon, modern browsers (`app.html`) | mark, transparent |
| `web/static/apple-icon-180.png` | 180×180 | iOS "Add to Home Screen" icon (`app.html`) | mark at 80% on white |
| `web/static/manifest-icon-192.maskable.png` | 192×192 | installed PWA icon (`manifest.json`) | mark at 60% on white (maskable safe zone) |
| `web/static/manifest-icon-512.maskable.png` | 512×512 | installed PWA icon and splash (`manifest.json`) | mark at 60% on white |

Not changed: `web/static/manifest.json` still names the PWA "Immich" (`name`,
`short_name`). Edit it if you want to rename the app.

**In-app logos come from a package, not this repo.** The top bar, login page,
onboarding, shared-link pages, error page and upload overlay all use `<Logo>` or
`immichLogo` from the `@immich/ui` npm package, which bundles its own SVGs
(`assets/immich-logo.svg`, `immich-logo-inline-light.svg`,
`immich-logo-inline-dark.svg`, plus stacked and FUTO variants). The places that
use them:

- `web/src/lib/components/shared-components/navigation-bar/NavigationBar.svelte`: top bar (inline/icon)
- `web/src/lib/components/layouts/AuthPageLayout.svelte`: login backdrop (`immichLogo`)
- `web/src/routes/auth/onboarding/OnboardingHello.svelte`, `web/src/routes/auth/passkey/+page.svelte`: big icon
- `web/src/lib/components/pages/SharedLinkPage.svelte`, `album-page/AlbumViewer.svelte`, `share-page/IndividualSharedViewer.svelte`: shared links
- `web/src/routes/ErrorLayout.svelte`, `web/src/routes/(user)/DragAndDropUploadOverlay.svelte`
- `web/src/lib/components/shared-components/side-bar/PurchaseInfo.svelte`, `web/src/routes/(user)/buy/SupporterBadge.svelte`

Rather than edit those Svelte files (each a possible merge conflict), the
`custom:brand-logos` plugin in `web/vite.config.ts` sends `@immich/ui`'s logo
imports to our files in `web/src/lib/branding/`:

| `@immich/ui` file | Ours |
|---|---|
| `immich-logo.svg` (icon) | `logo.svg`: the mark, square |
| any `*-dark.svg` variant | `logo-inline-dark.svg`: white wordmark, for dark mode |
| any other variant (inline, stacked, FUTO) | `logo-inline-light.svg`: navy wordmark |

That plugin plus its one line in the `plugins` list is the only upstream code
this fork changes. If a future `@immich/ui` renames its logo files, the
plugin stops matching and the Immich logo comes back. Check the top bar after
each upstream merge.

The inline logo is wider than Immich's (about 6:1 against 4:1) and keeps the
"BUILD • EXPLORE • CONNECT" tagline, which is very small at top-bar size. To drop
the tagline, remove the tagline path from the wordmark group in
`branding/hsl-logo.svg` and rerun the script.

### Server: email templates (`server/src/emails/components/`): not done

| File | Used for |
|---|---|
| `immich.layout.tsx` (line ~53) | header logo of every email; loads `https://immich.app/img/immich-logo-inline-light.png` from the internet |
| `futo.layout.tsx` (line ~53) | same, FUTO-branded variant |
| `footer.template.tsx` | app-store badges and "Immich project" link, from immich.app |

Emails load the logo from a URL, not from a file, so to rebrand them the inline
PNG must be hosted somewhere public (for example your own instance's web
`static/` folder, or any public URL) and the `src=` changed to point at it.

### Mobile app (`mobile/`): not done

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
(run inside `mobile/`, needs Flutter). To rebrand: render the sources from
`branding/hsl-logo.svg` (same names and sizes), then regenerate:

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

### Design source files (`design/`): left alone

`immich-logo.svg/.png`, `immich-logo-inline-{light,dark}.svg/.png`,
`immich-logo-stacked-{light,dark}.svg/.png`, `immich-text-{light,dark}.png`:
Immich's master artwork. Nothing loads these, so this fork keeps its own master
in `branding/` and leaves `design/` as upstream has it (fewer merge conflicts).

### Docs site (`docs/static/img/`): left alone

`favicon.ico`, `favicon.png`, `color-logo.png`, `immich-logo*.svg/png`,
`logomark-*.svg`: branding for the immich.app documentation website. A
self-hosted instance does not serve these, so this fork leaves them as they are.

## Deploying the rebranded web app

The official Docker image (`ghcr.io/immich-app/immich-server`) has the stock
web app built in. To see your logo on your instance, build the server image
from this fork (`server/Dockerfile`, build context = repo root) and point your
`docker-compose.yml` at that image instead of the official one.
