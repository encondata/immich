# Immich add-ons

The companion tools run as extra services in `docker/docker-compose.yml`, marked "custom add-ons". They are in that
file, not a separate one, because Slipway deploys a single compose file and runs each deploy from a fresh release folder.

| Tool | What it's for | How it runs | Port |
|---|---|---|---|
| [Immich Power Tools](https://github.com/immich-power-tools/immich-power-tools) | Bulk cleanup, date offsets, missing locations, merging people | `power-tools` service | 8001 |
| [ImmichFrame](https://github.com/immichFrame/ImmichFrame) | Slideshow on a spare monitor or digital frame | `immichframe` service | 8080 |
| [Immich Public Proxy](https://github.com/alangrainger/immich-public-proxy) | Shares links and albums publicly while Immich stays internal | `immich-public-proxy` service | 3000 |
| Workflows and WebAssembly plugins | Automations on upload, album add, face detection and similar events | Built into Immich v3; extra plugins load from `docker/plugins/` | n/a |
| [immich-go](https://github.com/simulot/immich-go) | Bulk imports, including Google Photos Takeout | CLI on any machine | n/a |
| [Lightroom Classic plugin](https://github.com/bmachek/lrc-immich-plugin) | Publish/export from Lightroom Classic | Installed in Lightroom | n/a |

If one of those host ports is taken, Slipway moves it and says so in the deploy log.

## Settings

Set these as environment variables on the Slipway instance (`example.env` lists them all), then deploy:

| Variable | For |
|---|---|
| `IMMICH_EXTERNAL_URL` | The address people use to reach Immich |
| `POWER_TOOLS_API_KEY` | Power Tools. An Immich API key with all permissions |
| `POWER_TOOLS_JWT_SECRET` | Power Tools. Any long random string (`openssl rand -hex 32`) |
| `IMMICHFRAME_ADMIN_PASSWORD` | ImmichFrame's `/admin` page |
| `IPP_PUBLIC_URL` | Public Proxy. The public URL shared links open on |
| `IMMICH_ALLOW_EXTERNAL_PLUGINS` | `true` to load the plugins in `docker/plugins/` |

Create each API key in Immich under **Account Settings > API Keys**. Give each tool its own key, so one can be revoked
without breaking the others. Power Tools also connects to Immich's Postgres with the `DB_*` values Immich already uses.

### ImmichFrame

Open `http://<host>:8080/admin`, sign in with `IMMICHFRAME_ADMIN_PASSWORD`, and add the Immich account:

- Server URL `http://immich-server:2283`, which is Immich as seen from inside the Docker network
- An API key with album.read, album.statistics, asset.view, asset.read, asset.statistics, face.read, memory.read,
  person.read, person.statistics and tag.read

The settings are kept in the `immichframe-config` volume, so they survive deploys. Point the frame's browser (or the
ImmichFrame Android or Frameo app) at `http://<host>:8080`.

### Public Proxy

1. Point a public hostname (for example `photos.example.com`) at port 3000 through your reverse proxy or tunnel.
   Keep Immich itself (port 2283) off the internet.
2. Set `IPP_PUBLIC_URL=https://photos.example.com` on the instance.
3. In Immich, set **Administration > Settings > Server > External domain** to the same URL, so share links point at
   the proxy.

### Workflow plugins

Workflows (**Administration > Workflows**) come with Immich v3's built-in core plugin, so nothing extra is needed for
them. To add third-party WebAssembly plugins, commit each one to its own folder under `docker/plugins/`, set
`IMMICH_ALLOW_EXTERNAL_PLUGINS=true` and deploy. See `docker/plugins/README.md`.

## Checking a deploy

On the host:

```bash
docker ps --format '{{.Names}}\t{{.Status}}' | grep -E 'immich|frame'
```

`immich_power_tools`, `immichframe` and `immich_public_proxy` should be listed next to `immich_server`.

## Tools that aren't containers

**immich-go** runs once per import, on whichever machine holds the photos:

```bash
brew install immich-go
immich-go upload from-google-photos --server=http://<immich-host>:2283 --api-key=<key> /path/to/takeout-*.zip
```

It needs an API key with the asset, album, tag, stack and job permissions listed in its README.

**Lightroom Classic plugin**: download `immich-plugin.lrplugin` from the
[releases page](https://github.com/bmachek/lrc-immich-plugin/releases), then add it in Lightroom under
**File > Plug-in Manager**.
