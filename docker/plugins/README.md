# Workflow plugins

Immich loads external WebAssembly workflow plugins from this folder when
`IMMICH_ALLOW_EXTERNAL_PLUGINS=true` is set on the Slipway instance.

Put each plugin in its own sub-folder, holding its `manifest.json` and the `.wasm` file the
manifest names, then commit it and deploy. Immich imports plugins when it starts.

Only add plugins whose source you trust: they run inside the Immich server.
