<div align="center">

# WBS Browser

**Your internet. Your space.**

A WopBlockStudio browser with an original Liquid Glass interface. Two Android editions are available; Windows is being developed separately.

![Android](https://img.shields.io/badge/Android-8.0%2B-3ddc84?style=flat-square) ![Status](https://img.shields.io/badge/Status-Public%20alpha-8b78ff?style=flat-square) ![Windows](https://img.shields.io/badge/Windows-In%20development-64748b?style=flat-square)

[Русский](README.md) · **English** · [Releases](https://github.com/woparh/wbs-browser/releases) · [License](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)

</div>

## Downloads

The current public test release is [0.1.12](https://github.com/woparh/wbs-browser/releases/tag/v0.1.12).

| Edition | Rendering engine | APK size | Download |
| --- | --- | ---: | --- |
| Lite | Android system WebView | 1.69 MB | [Lite APK](https://github.com/woparh/wbs-browser/releases/download/v0.1.12/WBS-Browser-Android-0.1.12-Lite.apk) |
| GeckoView | Bundled Mozilla engine, ARM64 | 105.38 MB | [GeckoView APK](https://github.com/woparh/wbs-browser/releases/download/v0.1.12/WBS-Browser-Android-0.1.12-GeckoView-arm64.apk) |

Both editions are named WBS Browser and share an interface, but use separate application IDs and different engines. GeckoView can update from 0.1.11 using a 5.70 MB patch when the installed base matches.

> [!WARNING]
> This is a test release, not a stable version. Google developer verification has not been completed, so Play Protect may warn about or block installation. Download APKs only from official releases, verify SHA-256 and keep system protection enabled.

## Interface

<p align="center">
  <img src="docs/screenshots/home.png" width="216" alt="WBS Browser home screen"> &nbsp;
  <img src="docs/screenshots/menu.png" width="216" alt="WBS Browser menu"> &nbsp;
  <img src="docs/screenshots/fullscreen.png" width="216" alt="WBS Browser fullscreen">
</p>

Actual screenshots of an earlier Android alpha, not mockups. The current design has changed. [Screenshot details](docs/screenshots/README.md).

## Features

- **Interface language.** Russian and English, selected on first launch or in Settings. Legal documents are available in both languages.
- **Loading animation.** GeckoView can display a blurred regular previous page in memory behind the glass lens. Turn it off in Privacy. Lite and private mode use the branded background without a website frame.

- **Personalization.** Liquid Glass, themes, palettes, wallpapers, visual shapes, fonts, clocks, weather and configurable touch effects. Lite mode reduces visual effects to conserve resources.
- **Speed Dial.** Add, move and remove shortcuts, choose the preferred number of tiles per row and use an adaptive layout on phones and tablets.
- **Navigation.** Compact top or bottom toolbar, auto-hide, fullscreen, website icon and hostname in the address bar; editing reveals the complete URL. Suggestions use local bookmarks, history and Speed Dial.
- **Tabs.** Thumbnails, search, pinning, closing and optional restoration of ordinary tab addresses. Preserving unsaved forms is not guaranteed.
- **Bookmarks.** Folders, local saves, HTML import/export, WBS pairing and separate opt-in cloud synchronization of explicitly saved bookmarks only. History, open tabs, passwords and cache are not uploaded.
- **Account.** Link a device through the official website, see the linked nickname and avatar, and open the official profile.
- **Tools and documents.** History, downloads, page actions, Android autofill, default-browser settings and bundled legal documents.
- **Sounds.** Seven separately configurable interface cues, disabled by default. Android silent mode and Do Not Disturb are respected.
- **Updates.** Foreground GitHub checks, compact updates from a matching base, hash and signature validation, and Android installation confirmation. Missing or damaged download blocks may be retried.

## Verification and limitations

Both editions build successfully, with no Android Lint errors. The test emulator confirmed that a preliminary Lite 0.1.12 update preserves ten synthetic tabs and switches to English. Final APK signatures and exact GeckoView update reconstruction were verified. The new loading background, legal-document return flow and website gestures still need real-device acceptance.

Physical compatibility across all phones, tablets and websites has not been established. Cross-device bookmark synchronization with the future Windows edition requires separate acceptance testing.

## Installation and help

Choose an edition in [Releases](https://github.com/woparh/wbs-browser/releases), check SHA-256 and install the signed APK through Android. Do not uninstall the existing browser before updating; keep a backup of important data. If something fails, include the app version, edition, device model and Android version when reporting it.

[Privacy](PRIVACY.md) · [Architecture](docs/ARCHITECTURE.md) · [Updates](docs/UPDATES.md) · [Changelog](CHANGELOG.md) · [Report an issue](https://github.com/woparh/wbs-browser/issues/new/choose)

## Project

**WopBlockStudio** · [Website](https://wopblockstudio.ru/) · [YouTube](https://www.youtube.com/@woparh) · [Telegram](https://t.me/woparh_official) · [Discord](https://discord.gg/woparh)
