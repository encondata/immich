# Branding (this fork)

This fork changes only Immich's logo and brand marks. Everything else stays as
upstream (`immich-app/immich`) has it.

## Branches

| Branch | Based on | Use it for |
|---|---|---|
| `main` | upstream `main` plus the branding commits | **what Slipway deploys.** Only `docker/docker-compose.yml` and `docker/hsl-branding/` are used: the server runs the official images at `IMMICH_VERSION`, never code built from `main` (see [Deploying](#deploying)) |
| `custom-branding` | upstream `main` plus the branding commits | the branding work; `main` is fast-forwarded to it |
| `custom-branding-vX.Y.Z` (e.g. `custom-branding-v3.4.2`) | the stable release tag `vX.Y.Z` | building the branded image that the branding asset for `vX.Y.Z` is made from |

When Immich publishes a new release, make a new release branch by copying the
branding commits onto the new tag, regenerate the images, then make a new branding
asset for it ([Making an asset](#making-an-asset-for-a-new-immich-release-or-new-artwork)):

```bash
git fetch upstream --tags
git switch -c custom-branding-vX.Y.Z vX.Y.Z
git cherry-pick <the branding commits from custom-branding>   # see: git log upstream/main..custom-branding
python3 branding/generate.py && git commit -am "Regenerate branding for vX.Y.Z"   # only if it changed anything
```

If a cherry-pick conflicts on an image or other generated file, take the branding
version (`git checkout --theirs <file>`) and rerun `generate.py`. If it conflicts on a
code file, keep upstream's version of the file and redo only the small branding edit
listed below. **Never take the whole file from another branch.**

To bring upstream changes into `main` (and `custom-branding`):

```bash
git fetch upstream
git switch custom-branding && git merge upstream/main
git push origin custom-branding custom-branding:main
```

Then read what changed in `docker/docker-compose.yml`: production runs the pinned
`IMMICH_VERSION` images with this file, so keep anything the release's own compose
file needs (for v3.4.2 that is `MACHINE_LEARNING_MODEL_REVISION: v2`, which upstream
`main` dropped).

Whenever possible we
**replace a file in place** (same path, same name, same pixel size) rather than
editing code, so a merge from upstream only conflicts if upstream changes that
same image. New code lives in new files (`branding/`, `web/src/lib/branding/`,
`server/src/emails/components/brand-logo*.ts`).

Upstream code files this fork edits (a few lines each, all marked "custom branding"
or using `appName` / `brandLogo`). These are the only places a merge can conflict on code:

- `web/vite.config.ts`: the `custom:brand-logos` plugin
- `web/static/manifest.json`: app name
- `web/src/routes/+layout.svelte`, `web/src/routes/+layout.ts`,
  `web/src/lib/components/pages/SharedLinkPage.svelte`, `SharedLinkErrorPage.svelte`: tab title
- `server/src/emails/components/immich.layout.tsx`: email header logo
- `server/src/repositories/email.repository.ts`: attach the email logo when sending
- `docker/docker-compose.yml`: `immich-server` runs `hsl-branding/apply.sh` first (see [Deploying](#deploying))

## Status

| Area | State |
|---|---|
| Web app (favicons, PWA icons, in-app logos) | **Done**: HackSpaceLabs logo |
| Web app name (installed app, browser tab) | **Done**: "HackSpaceLabs Photos" (home-screen label "HSL Photos") |
| Email header logo | **Done**: HackSpaceLabs logo, sent inside the email |
| Mobile app (app icons, splash, in-app logos) | **Done**: HackSpaceLabs logo (only shows if you build your own app) |
| `design/`, docs site | Left as upstream on purpose |

## Source artwork

`branding/hsl-logo.svg` is the master: the HackSpaceLabs inline logo in vector form
(the "H" mark plus the "HACKSPACELABS / BUILD • EXPLORE • CONNECT" wordmark). It is
the same artwork as the PNGs in `~/Developer/Common_Elements`
(`hsl-logo-full-transparent.png`, `hsl-h-transparent.png`).

Every web, mobile and email logo file is generated from it:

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

**App name.** The installed web app and browser tab say "HackSpaceLabs Photos":

- `web/static/manifest.json`: `name` "HackSpaceLabs Photos", `short_name` "HSL Photos" (the home-screen label)
- `web/src/lib/branding/index.ts`: `appName`, used for tab titles ("Photos - HackSpaceLabs Photos").
  Four upstream files have a one-line change to use it in place of the literal "Immich":
  `web/src/routes/+layout.svelte`, `web/src/routes/+layout.ts`,
  `web/src/lib/components/pages/SharedLinkPage.svelte`, `SharedLinkErrorPage.svelte`

To rename again, change both `manifest.json` and `appName`. "Immich" still appears
in the app's translated text (for example in settings, onboarding and the "About" box)
and in the server's API docs title. Those are text, not branding marks, and changing
them would mean editing 56 English strings in `i18n/en.json` and every translation.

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

The plugin and its one line in the `plugins` list are the only changes to
`web/vite.config.ts`. If a future `@immich/ui` renames its logo files, the
plugin stops matching and the Immich logo comes back. Check the top bar after
each upstream merge.

The inline logo is wider than Immich's (about 6:1 against 4:1) and keeps the
"BUILD • EXPLORE • CONNECT" tagline, which is very small at top-bar size. To drop
the tagline, remove the tagline path from the wordmark group in
`branding/hsl-logo.svg` and rerun the script.

**Privacy policy.** `web/static/privacy.html` is a short privacy page served at
`https://photos.hackspacelabs.com/privacy.html`. Google's OAuth consent screen
(the "Sign in with Google" setup in the Immich Cloud project) links to it, and
Google needs that link before the app can be published. It's a new file, so
upstream merges never touch it.

### Server: email header (`server/src/emails/`): done

Upstream's emails load the header logo from `https://immich.app/img/immich-logo-inline-light.png`.
This fork sends the logo inside each email instead, so nothing has to be hosted publicly:

- `server/src/emails/components/brand-logo.data.ts`: the logo as a base64 PNG (590×96, shown at
  295×48), **generated** by `branding/generate.py`
- `server/src/emails/components/brand-logo.ts`: shows it as a `data:` image, so the admin
  "email template preview" works, and `withBrandLogo()` swaps that for an inline attachment
  (`cid:brand-logo`) when an email is sent, because many mail clients (Gmail included) block `data:` images
- `server/src/emails/components/brand-logo.spec.ts`: tests for both
- Upstream files changed: `immich.layout.tsx` (the header `<Img>`, a few lines) and
  `server/src/repositories/email.repository.ts` (`sendEmail` calls `withBrandLogo`, a few lines)

Left as upstream:

- `footer.template.tsx`: the App Store and Google Play badges for the Immich app, and the
  "Immich project is available under GNU AGPL v3" line. That line is the license notice
  for the software, so it stays.
- `futo.layout.tsx`: only used by the license email, which this server never sends.
- Email text and subjects that mention Immich, such as "Test email from Immich".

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

## Deploying

Immich is deployed by Slipway as a **Compose instance of this fork**, from
`docker/docker-compose.yml` on `main`, exactly as before.
It still runs the **official** `ghcr.io/immich-app/immich-server` image: nothing is built
on the server, and the deploy procedure doesn't change.

The branding is added when the container starts:

1. `docker/hsl-branding/release.env` names a **branding asset**: a `.tar.gz` attached to a
   GitHub release of this fork, with its SHA-256 and the Immich version it was built for.
2. `docker/docker-compose.yml` starts `immich-server` through `docker/hsl-branding/apply.sh`
   (mounted read-only from the deployed repository). The script downloads the asset once
   into the `hsl-branding-cache` volume, checks the SHA-256, replaces `/build/www` with
   the branded web app and copies in the changed server files, then starts Immich exactly
   as the image would (`tini -- /bin/bash -c start.sh`).
3. If the image is a different Immich version than the asset (for example after
   `IMMICH_VERSION` moves to a newer release), or the download or checksum fails, it logs
   why and **starts stock Immich**. It never stops Immich from starting.

See what it did with `docker logs immich_server 2>&1 | grep hsl-branding`:

```text
[hsl-branding] applied hsl-branding-v3.4.2-r1.tar.gz          # first start after a deploy
[hsl-branding] already applied (hsl-branding-v3.4.2-r1.tar.gz) # a restart of the same container
[hsl-branding] this is Immich 3.4.3 but the branding is for 3.4.2: skipped
[hsl-branding] starting stock Immich
```

**Keep `IMMICH_VERSION` pinned** (`v3.4.2`, not `release` or `v3`) so an Immich update
happens when you choose to make a matching asset, not silently. Keep
`immich-machine-learning` on the same version.

### What the asset holds

| Path | What it is |
|---|---|
| `IMMICH_VERSION` | the Immich version it fits, such as `3.4.2` |
| `www/` | the whole branded web app, built from this branch (logos, name, `privacy.html`) |
| `server-dist/` | only the server files that differ from the official image: the email layout, the email repository and the `brand-logo` modules |

### Making an asset (for a new Immich release or new artwork)

On the release branch (see [Branches](#branches)):

```bash
# 1. Build the branded server image. It is only the input for the asset, not deployed.
docker buildx build --platform linux/amd64 -f server/Dockerfile -t hsl-immich-server:v3.4.2-hsl --load .

# 2. Pack what differs from the official image, and point release.env at it.
OUT_DIR=~/Developer/immich-images branding/make-deploy-asset.sh 3.4.2 r1

# 3. Publish the file under a tag of the same name, then commit and push release.env.
gh release create hsl-branding-v3.4.2-r1 ~/Developer/immich-images/hsl-branding-v3.4.2-r1.tar.gz \
  --repo encondata/immich --target custom-branding-v3.4.2 --title "HackSpaceLabs branding for Immich v3.4.2 (r1)"
git add docker/hsl-branding/release.env && git commit -m "Branding asset hsl-branding-v3.4.2-r1"
```

Then deploy as usual. Use a new revision (`r2`, `r3`…) for every new asset, even for the
same Immich version: a published asset is never replaced, because `release.env` pins its checksum.

The asset is built from the same Immich version as the official image it goes into, and
`make-deploy-asset.sh` refuses to pack if either image reports another version.
