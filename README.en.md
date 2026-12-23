<div align="center">

# WBS Browser

**Your internet. Your space.**

A WopBlockStudio browser with an original Liquid Glass interface.<br>
Two Android editions · Windows under development.

![Status](https://img.shields.io/badge/Status-Public%20alpha-8b78ff?style=flat-square)
![Android](https://img.shields.io/badge/Android-8.0%2B-3ddc84?style=flat-square)
![Windows](https://img.shields.io/badge/Windows-In%20development-64748b?style=flat-square)

[Русский](README.md) · **English** · [Releases](https://github.com/woparh/wbs-browser/releases) · [License](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)

</div>

---

> [!WARNING]
> **Before installing.** WBS Browser is a public test build. Google developer verification has not yet been completed, so Google Play Protect may warn about or block installation. Download APKs only from official GitHub Releases and verify SHA-256. Keep system protection enabled. If installation is blocked, [report an issue](https://github.com/woparh/wbs-browser/issues/new/choose).

## Downloads

**Current public test release:** [0.1.3](https://github.com/woparh/wbs-browser/releases/tag/v0.1.3).

| Edition | Rendering engine | APK | Download |
| --- | --- | ---: | --- |
| Lite | Android system WebView (Chromium) | 1.23 MiB | [Lite APK](https://github.com/woparh/wbs-browser/releases/download/v0.1.3/WBS-Browser-Android-0.1.3-Lite.apk) |
| GeckoView | Mozilla GeckoView, bundled (ARM64) | 100.12 MiB | [GeckoView APK](https://github.com/woparh/wbs-browser/releases/download/v0.1.3/WBS-Browser-Android-0.1.3-GeckoView-arm64.apk) |

Both apps are displayed as **WBS Browser** and have separate application IDs. They share the interface but rendering capabilities may differ. Choose Lite for a small download, or GeckoView for an embedded rendering engine. The builds are available for public alpha testing.

## Interface

<p align="center">
  <img src="docs/screenshots/home.png" width="216" alt="WBS Browser home screen"> &nbsp;
  <img src="docs/screenshots/menu.png" width="216" alt="Glass menu"> &nbsp;
  <img src="docs/screenshots/fullscreen.png" width="216" alt="Fullscreen with hidden toolbar">
</p>

<div align="center">Home · Liquid Glass menu · Fullscreen</div>

Actual earlier-alpha Android 9 emulator screenshots, not mockups; current styling has changed. [Screenshot provenance and additional QA captures](docs/screenshots/README.md).

## Current alpha features

- **Liquid Glass** — translucent surfaces, gradients, selectable visual shapes, palettes, wallpapers and interface fonts.
- **Speed Dial** — customizable website shortcuts, adding, moving and removing tiles; WBS shortcut stays fixed.
- **Tabs** — compact fullscreen searchable cards with real thumbnails and an overflow menu, swipe-to-close, pinning, undo, and optional restoration of ordinary tab addresses across restarts and upgrades (not form contents).
- **Navigation** — compact toolbar, fullscreen, optional auto-hide and a native reveal control.
- **Bookmarks** — local storage, ordering, HTML import and export.
- **Personalization** — palettes, wallpaper gallery, adjustable opacity, a snow switch, shapes, fonts, Work/Game/Lite modes, settings search and widgets.
- **History and privacy** — searchable, clearable history; confirmed cookie and cache clearing. Private browsing is not implemented yet.

- **Updates** — GitHub release checks, a dialog with download size and release notes, and standard Android installation confirmation. GeckoView supports compact updates from alpha.7. Starting with 0.1.1, the downloader preserves valid blocks and retries only missing or corrupt parts. First-time APK downloads from an external browser remain outside WBS control.

The signed ARM64 patch from 0.1.2 to 0.1.3 is 1.95 MB rather than 104.99 MB (98.15% less transfer). Installation of alpha.7 on physical Android 14 ARM64 was confirmed after repairing corrupted blocks. Physical 0.1.3 acceptance is pending.

## Verification

Non-debuggable release APKs, Android 8.0 or later. SHA-256 digests are recorded in the [release notes](https://github.com/woparh/wbs-browser/releases/tag/v0.1.3). Both editions passed Android Lint, 127 repeated JVM checks, independent verification of signatures, 105 block hashes, architecture and exact patch reconstruction; menu and tabs were tested on Android 9. Google Play Protect has not confirmed review; compatibility with all devices and sites is not guaranteed.

<details>
<summary>Functional QA screenshots</summary>

<p align="center">
  <img src="docs/screenshots/tabs-qa.png" width="216" alt="Two adjacent tabs on a synthetic test page">
  <img src="docs/screenshots/geckoview-qa.png" width="216" alt="Local GeckoView rendering test">
</p>

The pages are synthetic local test fixtures, not production websites. See the [screenshot notes](docs/screenshots/README.md) for precise versions.

</details>

## Installation

1. Open the **Releases** section and choose an edition.
2. Verify its version and SHA-256.
3. Install on a compatible Android device. Android may request permission to install from the selected source. Keep a backup of important data.

This is a public alpha, not a stable release. Account synchronization, private browsing and the Windows application are still under development. The interface's documentation is available in English and Russian; full app UI localization is not yet a release claim.

## Project documentation

[Privacy](PRIVACY.md) · [Architecture](docs/ARCHITECTURE.md) · [Updates](docs/UPDATES.md) · [Changelog](CHANGELOG.md) · [Report an issue](https://github.com/woparh/wbs-browser/issues/new/choose)

GeckoView installation on a physical Android 14 ARM64 device has been confirmed. Compatibility across other devices is still being verified.

## Windows

The desktop browser is being developed separately. The Windows installer and source will be added after verification and owner approval.

## Project

**WopBlockStudio** · [Website](https://wopblockstudio.ru/) · [YouTube](https://www.youtube.com/@woparh) · [Telegram](https://t.me/woparh_official)

© 2026 WopBlockStudio / Andrey Khrapov (Woparh). Original materials are protected; third-party components retain their own licenses.
