# WBS Browser — architecture / архитектура

The repository currently contains documentation, signed Android APK release assets and update metadata. Android source is maintained separately until the owner authorizes a source release; the Windows project is not yet included. GitHub's automatic source archives for now contain documentation and update tooling, not browser source.

## Android source layout (local development)

```text
app/src/main/                 Shared app shell, native UI, data models and resources
  .../BrowserEngine.java      Engine contract; independent of WebView or GeckoView
  .../MainActivity.java       UI, navigation, current settings and home layout
  .../BrowserModel.java       Logical tabs and recently closed tabs
  .../AddressPolicy.java      URL/search and external protocol policy
  .../HomeState.java          Tablo and widget ordering
  .../BookmarkCodec.java      Bookmarks import/export
  .../UpdatePolicy.java       Update manifest validation (alpha.6)
  .../UpdateTransport.java    Restricted HTTPS and APK transfer (alpha.6)
  .../UpdateController.java   Update UI and lifecycle (alpha.6)
  .../UpdateInstallReceiver.java Android installation result (alpha.6)
app/src/lite/                System WebView backend (Chromium)
app/src/gecko/               GeckoView backend (ARM64 + x86_64 QA)
tests/                        Model tests, local HTTP fixtures, reproducible Android QA
```

The engines are different adapters behind one interface, not copies of UI code. The app IDs are separate: `ru.wopblockstudio.nextandroid.lite` and `ru.wopblockstudio.nextandroid`. Displayed app name is WBS Browser in both editions.

### Identified engineering debt

The shared Activity is still large. Keep new concerns in independent modules (update coordinator, appearance, home/tab overview, settings, storage), and extract UI components incrementally with behavior/regression tests rather than introducing a duplicate Android app. Build artifacts, AVDs, toolchains, logs, debug keys and personal configuration stay outside version-controlled project source.

## GitHub distribution

- Root: bilingual README, license, third-party notices, security policy and changelog.
- `docs/screenshots/`: actual emulator screenshots, exact provenance.
- `docs/UPDATES.md`: release and updater contract.
- `updates/android.json`: single update feed for both editions, not executable code.
- `scripts/publish_android_manifest.py`: validates published release assets and rejects rollback.
- `.github/workflows/android-updates.yml`: public release event only; validates assets before updating the feed, never runs on private releases. No user token or signing key in the repository.
- Releases: APK binaries are attached assets, never stored as large Git blobs. GeckoView is ARM64; the x86 build is only for QA.

The APK distribution includes its corresponding source notices for third-party components. Windows will become a separate platform module when its source is ready; no placeholder installer or fabricated screenshot is published.
