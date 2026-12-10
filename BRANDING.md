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
| Mobile app (app icons, splash, in-app logos) | **Done**: HackSpaceLabs logo (only shows if you build your own app) |
| `design/`, docs site | Left as upstream on purpose |

## Source artwork

`branding/hsl-logo.svg` is the master: the HackSpaceLabs inline logo in vector form
(the "H" mark plus the "HACKSPACELABS / BUILD • EXPLORE • CONNECT" wordmark). It is
the same artwork as the PNGs in `~/Developer/Common_Elements`
(`hsl-logo-full-transparent.png`, `hsl-h-transparent.png`).

Every web and mobile logo file is generated from it:

```bash
python3 branding/generate.py   # needs rsvg-convert (brew install librsvg) and macOS sips
```

To change the logo later, replace `branding/hsl-logo.svg` and rerun the script.
The script expects the SVG's first `<g>` to be the mark and the wordmark to be
`<g fill="#01355D">`, with paths using only absolute M/L/C/Q/Z commands (it
measures them itself). A logo with a different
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

### Mobile app (`mobile/`): done

Every file below is replaced in place by `branding/generate.py` (same path, name
and pixel size, except where noted), so no Dart, Gradle or Xcode file changes.
Flutter isn't needed: the script draws the platform icons itself rather than
running `flutter_launcher_icons` / `flutter_native_splash`. Their configs in
`pubspec.yaml` and `flutter_native_splash.yaml` still point at the same file
names, so running those tools later gives the same result.

**Flutter assets** in `mobile/assets/`, used directly by the app's widgets:

| File | Used for | Generated as |
|---|---|---|
| `immich-logo.png` (2366×2318) | in-app logo (`lib/widgets/common/immich_logo.dart`, splash screen, login spinner, profile menu) | mark, transparent |
| `immich-logo.svg` | master copy of the mark (not loaded by the app) | mark, square |
| `immich-logo-inline-light.svg` / `-dark.svg` | app bar title (`lib/widgets/common/immich_sliver_app_bar.dart`, 40 px tall) | full logo; dark has a white wordmark |
| `immich-logo-inline-light.png` / `-dark.png` | not loaded by the app | full logo, 3038 wide (**height now 494**, to keep our proportions) |
| `immich-text-light.png` / `-dark.png` | wordmark on splash and menu (`immich_title_text.dart` tints it to the theme colour, `app_bar_dialog.dart`) | wordmark only, 2587 wide (**height now 338**) |
| `immich-logo-w-bg.png`, `immich-logo-w-bg-android.png` | icon sources for `flutter_launcher_icons`, store listing | mark at 80% on white |
| `immich-logo-android-adaptive-icon.png` (324) | adaptive-icon foreground source | mark at 46%, transparent |
| `immich-splash.png` (320) | launch splash source | mark, transparent |
| `immich-splash-android12.png` (1152) | Android 12+ splash source | mark at 46%, transparent |
| `immich-logo.json` | animated logo (Lottie), not used by the app | **left as Immich** |

Our logo is about 6:1 wide, against Immich's 4:1. In the app bar it is 40 px tall
and scales down if the bar is too narrow, so the tagline is very small there.

**Android** (`mobile/android/app/src/main/res/`):

- `mipmap-{m,h,xh,xxh,xxxh}dpi/ic_launcher.png`: legacy launcher icon, mark at 92%, transparent
- `drawable/ic_launcher_foreground.xml`: adaptive-icon foreground (Android 8+), the mark's
  own paths as a vector, scaled to 46% so it stays inside the 66dp safe zone. The background
  stays white (`values/colors.xml` → `ic_launcher_background`, unchanged).
- `drawable/ic_launcher_monochrome.xml`: themed icon (Android 13+), same paths in white
- `drawable-*/notification_icon.png`: status-bar icon, white silhouette of the mark
- `drawable-*/splash.png`: pre-Android 12 splash, mark, transparent
- `drawable-*/android12splash.png`, `drawable-night-*/android12splash.png`: Android 12+ splash, mark at 46%
- `drawable*/background.png`, `launch_background.xml`: splash background colours, **unchanged** (`#f6f8fe` light, black dark)
- Store icons: `mobile/android/fastlane/metadata/android/en-US/images/icon.png`,
  `mobile/android/metadata/en-US/images/icon.png`, mark at 70% on white

**iOS** (`mobile/ios/Runner/Assets.xcassets/`):

- `AppIcon.appiconset/*.png` (16 to 1024 px, each named by its size): mark at 75% on white. `Contents.json` is unchanged.
- `LaunchImage.imageset/LaunchImage{,@2x,@3x}.png`: launch screen, mark, transparent
- `LaunchBackground.imageset`: background colours, **unchanged**

**Not rebranded on mobile:** the app's name ("Immich" on the home screen: Android `@string/app_name`,
iOS `PRODUCT_NAME` in the Xcode project), its bundle ID, and text such as
"Immich" in translations. Only the artwork is changed.

You only see any of this if you build and install your own copy of the app. The
stock Immich app from the app stores works with a rebranded server, but it keeps
the Immich logo.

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
