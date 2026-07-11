# AlwaysStrong changelog

## v1.0.1-okh2

- Preserve hourly keybox/fingerprint refresh and automatic attestation targets.
- Abort installation on conflicting modules instead of deleting them.
- Report conflicts at boot without disabling or removing anything.
- Structurally validate remotely downloaded keyboxes before activation.
- Preserve the previous keybox as `keybox.xml.previous` before rotation.
- Rebuild the committed native watcher/fetcher helpers from their checked-in Rust sources.
- Actually extract the bundled native TLS fetcher during module installation;
  upstream packaged it but only installed the watcher, causing keybox downloads
  to fall back to unreliable BusyBox `wget`.

## v1.0.1

Hotfix, same upstream as v1.0.0.

- Added a native fetcher (Rust/rustls) so the keybox downloads on every device — busybox's TLS was stalling on the mirror.
- Action button no longer hangs, and it stops force-enabling Magisk's Enforce DenyList.
- Smaller banner / lighter zip.

## v1.0.0

Initial release.

- Bundles TEESimulator-RS v6.0.1-282 (Rust TEE simulator, hardware attestation injection)
- Bundles PlayIntegrityFork v17 (zygisk Build/property spoofing for GMS DroidGuard)
- Installer removes conflicting standalone modules (TrickyStore, PIF, USNF, MHPC, etc.)
- Bootloader / verified-boot prop spoofing in `post-fs-data.sh`
- Late OEM-specific prop spoofing in `service.sh` (Samsung, Realme, OnePlus, Xiaomi, Oppo)
- Action button refreshes fingerprint via `autopif4` and restarts PI processes via `killpi`
- Optional keybox auto-fetch (`keybox_fetch.sh`) — set `KEYBOX_URL` to any raw HTTPS URL
- Daemon classpath renamed to `tee_classes.dex` so PIF zygisk's `classes.dex` lookup doesn't collide
- `build.sh` / `build.ps1` download pinned upstream release ZIPs and repackage — rebuild on any upstream release by bumping the version variables
