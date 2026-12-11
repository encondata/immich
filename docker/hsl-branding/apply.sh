#!/bin/sh
# Custom branding (see BRANDING.md): runs inside the official immich-server image before Immich starts.
#
# It fetches the HackSpaceLabs branding asset named in release.env from GitHub (once, then from the
# hsl-branding-cache volume), checks its SHA-256, puts the branded web app and email code in place,
# and then starts Immich exactly as the image would (tini -- /bin/bash -c start.sh).
#
# It never stops Immich from starting: if the image is a different Immich version than the asset
# was built for, or the download or checksum fails, it logs why and starts stock Immich.
set -u

HERE=$(dirname "$0")
CACHE=/hsl-branding-cache
WWW=/build/www
SERVER_DIST=/usr/src/app/server/dist
MARKER="$WWW/.hsl-branding"

log() { echo "[hsl-branding] $*"; }

apply_branding() {
  # shellcheck source=release.env
  . "$HERE/release.env" || return 1

  image_version=$(node -p "require('/usr/src/app/server/package.json').version") || return 1
  if [ "$image_version" != "$HSL_BRANDING_IMMICH_VERSION" ]; then
    log "this is Immich $image_version but the branding is for $HSL_BRANDING_IMMICH_VERSION: skipped"
    return 1
  fi

  if [ "$(cat "$MARKER" 2>/dev/null)" = "$HSL_BRANDING_SHA256" ]; then
    log "already applied ($HSL_BRANDING_ASSET)"
    return 0
  fi

  mkdir -p "$CACHE"
  asset="$CACHE/$HSL_BRANDING_ASSET"
  if ! echo "$HSL_BRANDING_SHA256  $asset" | sha256sum --check --status 2>/dev/null; then
    log "downloading $HSL_BRANDING_URL"
    if ! curl --fail --silent --show-error --location --retry 3 --max-time 300 -o "$asset.part" "$HSL_BRANDING_URL"; then
      rm -f "$asset.part"
      log "download failed"
      return 1
    fi
    if ! echo "$HSL_BRANDING_SHA256  $asset.part" | sha256sum --check --status; then
      rm -f "$asset.part"
      log "checksum mismatch for the download"
      return 1
    fi
    mv "$asset.part" "$asset"
  fi

  work=$(mktemp -d) || return 1
  if ! tar --no-same-owner -xzf "$asset" -C "$work" || [ "$(cat "$work/IMMICH_VERSION" 2>/dev/null)" != "$image_version" ]; then
    rm -rf "$work"
    log "the asset is damaged or for another Immich version"
    return 1
  fi

  # Server files first: each one is copied next to its target and then renamed over it.
  (cd "$work/server-dist" && find . -type f) | while read -r file; do
    mkdir -p "$(dirname "$SERVER_DIST/$file")"
    cp "$work/server-dist/$file" "$SERVER_DIST/$file.hsl-new" && mv "$SERVER_DIST/$file.hsl-new" "$SERVER_DIST/$file" || exit 1
  done || { rm -rf "$work"; log "could not copy the server files"; return 1; }

  # Then the whole web app, swapped in one rename.
  rm -rf "$WWW.hsl-new" "$WWW.stock"
  if ! cp -a "$work/www" "$WWW.hsl-new"; then
    rm -rf "$WWW.hsl-new" "$work"
    log "could not copy the web app"
    return 1
  fi
  if ! mv "$WWW" "$WWW.stock"; then
    rm -rf "$WWW.hsl-new" "$work"
    log "could not swap in the web app"
    return 1
  fi
  if ! mv "$WWW.hsl-new" "$WWW"; then
    mv "$WWW.stock" "$WWW"
    rm -rf "$WWW.hsl-new" "$work"
    log "could not swap in the web app"
    return 1
  fi
  rm -rf "$WWW.stock"
  echo "$HSL_BRANDING_SHA256" > "$MARKER"
  rm -rf "$work"
  log "applied $HSL_BRANDING_ASSET"
}

apply_branding || log "starting stock Immich"

exec /bin/bash -c "$@"
