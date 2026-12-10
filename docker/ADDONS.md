# Immich add-ons

This setup adds companion tools to our Immich stack. `docker-compose.addons.yml` is layered on top of the stock
`docker-compose.yml`, which we leave unchanged so upstream releases merge cleanly (see `BRANDING.md`).

| Tool | What it's for | How it runs | Default port |
|---|---|---|---|
| [Immich Power Tools](https://github.com/immich-power-tools/immich-power-tools) | Bulk cleanup, date offsets, missing locations, merging people | Container (profile `power-tools`) | 8001 |
| [ImmichFrame](https://github.com/immichFrame/ImmichFrame) | Slideshow on a spare monitor or digital frame | Container (profile `frame`) | 8080 |
| [Immich Public Proxy](https://github.com/alangrainger/immich-public-proxy) | Shares links and albums publicly while Immich stays internal | Container (profile `public-proxy`) | 3000 |
| Workflows and WebAssembly plugins | Automations on upload, album add, face detection, and similar events | Built into Immich v3, plus a plugins folder mount | n/a |
| [immich-go](https://github.com/simulot/immich-go) | Bulk imports, including Google Photos Takeout | CLI on any machine, not a container | n/a |
| [Lightroom Classic plugin](https://github.com/bmachek/lrc-immich-plugin) | Publish/export from Lightroom Classic to Immich | Installed in Lightroom on the desktop | n/a |

Power Tools and Public Proxy need Immich 3.0 or newer. Our `.env` already uses `IMMICH_VERSION=v3`.

## Setup

```bash
cd docker
cat addons.example.env >> .env          # then fill in the new values
cp immichframe/Settings.example.yml immichframe/Settings.yml   # then set ApiKey
docker compose -f docker-compose.yml -f docker-compose.addons.yml up -d
```

To skip typing both `-f` flags every time, add this line to `.env`:

```
COMPOSE_FILE=docker-compose.yml:docker-compose.addons.yml
```

`COMPOSE_PROFILES` in `.env` sets which add-ons start. Remove a profile from it to turn that add-on off.

### API keys

Create each key in Immich under **Account Settings > API Keys**. Give each tool its own key, so you can revoke one without
breaking the others.

- **Power Tools**: all permissions. Set `POWER_TOOLS_API_KEY` in `.env`. Power Tools also connects to Immich's Postgres
  directly, using the `DB_*` values already in `.env`.
- **ImmichFrame**: read-only permissions, listed in `Settings.example.yml`. Set it as `ApiKey` in `immichframe/Settings.yml`.
- **Public Proxy**: needs no key. It can only see what is already shared by link.

### Public Proxy

1. Point a public hostname (for example `photos.example.com`) at port 3000 through your reverse proxy or tunnel. Keep
   Immich itself (port 2283) off the internet.
2. Set `IPP_PUBLIC_URL=https://photos.example.com` in `.env`.
3. In Immich, set **Administration > Settings > Server > External domain** to the same URL, so share links point at
   the proxy.

### ImmichFrame

Open `http://<host>:8080` on the frame's browser (or use the ImmichFrame Android or Frameo apps). Settings are read
from `Settings.yml` on the first start. After that the admin page at `/admin` (password `IMMICHFRAME_ADMIN_PASSWORD`)
manages them, unless `IMMICHFRAME_CONFIG_SOURCE=file`.

### Workflow plugins

Workflows (**Administration > Workflows** in the web app) come with Immich v3's built-in core plugin, so nothing extra
is needed for them. To add third-party WebAssembly plugins:

1. Put each plugin in its own folder under `docker/plugins/` (or `IMMICH_PLUGINS_LOCATION`), with its `manifest.json`
   and the `.wasm` file the manifest names.
2. Set `IMMICH_ALLOW_EXTERNAL_PLUGINS=true` in `.env` and restart `immich-server`. Plugins load at startup.

Only install plugins whose source you trust. They run inside the Immich server.

## Tools that aren't containers

**immich-go** runs once per import, on whichever machine holds the photos:

```bash
brew install immich-go
immich-go upload from-google-photos --server=http://<immich-host>:2283 --api-key=<key> /path/to/takeout-*.zip
immich-go upload from-folder --server=http://<immich-host>:2283 --api-key=<key> /path/to/photos
```

It needs an API key with the asset, album, tag, stack and job permissions listed in its README.

**Lightroom Classic plugin**: download `immich-plugin.lrplugin` from the
[releases page](https://github.com/bmachek/lrc-immich-plugin/releases), then add it in Lightroom under
**File > Plug-in Manager**. Setup steps are on the project wiki.
