<div align="center">

# WBS Browser

**Your internet. Your space.**

A WopBlockStudio browser with an original Liquid Glass interface. Two Android editions are available in open beta. Windows is developed separately and has not been released.

![Android](https://img.shields.io/badge/Android-8.0%2B-3ddc84?style=flat-square) ![Status](https://img.shields.io/badge/Beta-0.1.33%20%7C%20Android-8b78ff?style=flat-square) ![Windows](https://img.shields.io/badge/Windows-In%20development-64748b?style=flat-square)

[Русский](README.md) · **English** · [Releases](https://github.com/woparh/wbs-browser/releases) · [License](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)

</div>

## Android open beta

**Join the WBS Browser beta.** Two signed 0.1.33 builds are available. No account is required for ordinary browsing or beta participation. Test builds may contain bugs; help us find them before a stable release.

[Download the beta](#downloads) · [What to test](#help-test-wbs-browser) · [Report an issue](https://github.com/woparh/wbs-browser/issues/new/choose) · [WBS community](https://t.me/wopblockstudio_chat)

## Downloads

Current download version: **[0.1.33](https://github.com/woparh/wbs-browser/releases/tag/v0.1.33)**.

| Edition | Rendering engine | APK size | Download |
| --- | --- | ---: | --- |
| Lite | Android system WebView | 33.84 MB | [Lite APK](https://github.com/woparh/wbs-browser/releases/download/v0.1.33/WBS-Browser-Android-0.1.33-Lite.apk) |
| GeckoView | Bundled Mozilla engine, ARM64 | 108.31 MB | [GeckoView APK](https://github.com/woparh/wbs-browser/releases/download/v0.1.33/WBS-Browser-Android-0.1.33-GeckoView-arm64.apk) |

Both editions are named WBS Browser and share an interface, but use separate application IDs and different engines. GeckoView 0.1.32 can update through the built-in updater with a 3.39 MB patch from a matching base. Download the full APK for a first-time installation.

> [!WARNING]
> This is a test release, not a stable version. Google developer verification has not been completed, so Play Protect may warn about or block installation. Download APKs only from official releases, verify SHA-256 and keep system protection enabled.

## Android 0.1.31 interface

<p align="center">
  <img src="docs/screenshots/android-0.1.31-lite-home-dark.png" width="216" alt="WBS Browser 0.1.31 Lite — Home in the dark Coral theme"> &nbsp;
  <img src="docs/screenshots/android-0.1.31-lite-onboarding-dark.png" width="216" alt="WBS Browser 0.1.31 Lite — first launch and language selection">
</p>

**Actual screenshots from signed Lite 0.1.31**, Android 15 (x86_64), test emulator, clean profile, dark Coral theme. Home shows the clock, Speed Dial and a weather widget with no city selected. These are not mockups. [Light theme and previous builds](docs/screenshots/README.md).

## Features

- **Interface language.** Russian and English, selected on first launch or in Settings. Legal documents are available in both languages.
- **Loading animation.** GeckoView can display a blurred regular previous page in memory behind the glass lens. Turn it off in Privacy. Lite and private mode use the branded background without a website frame.
- **Personalization.** Liquid Glass, themes, palettes, wallpapers, visual shapes, fonts, clocks, weather and configurable touch effects. Lite mode reduces visual effects to conserve resources.
- **Speed Dial.** Add, move and remove shortcuts, choose the preferred number of tiles per row and use an adaptive layout on phones and tablets.
- **Navigation.** Compact top or bottom toolbar, auto-hide, fullscreen, website icon and hostname in the address bar; editing reveals the complete URL. Suggestions use local bookmarks, history and Speed Dial. A reading option reveals the hidden toolbar only via its handle.
- **Tabs.** Thumbnails, search, pinning, closing and optional restoration of ordinary tab addresses. Preserving unsaved forms is not guaranteed.
- **Bookmarks.** Folders, local saves, HTML import/export, WBS pairing and separate opt-in cloud synchronization of explicitly saved bookmarks only. History, open tabs, passwords and cache are not uploaded.
- **Account.** Link a device through the official website, see the linked nickname and avatar, and open the official profile.
- **WBS translator.** Selected-text and page translation, automatic source-language detection, adjustable source and target languages, optional site auto-translation and return to the original page. With separate consent, Russian and English are prepared automatically over Wi-Fi; mobile data can be allowed separately. On-device translation uses downloaded models; optional online Google translation requires a separate action. GeckoView provides one branded toolbar for ordinary selections: copy, translate, configured search, find on page and share. Lite uses the native toolbar with WBS actions.
- **Downloads.** File list, progress and speed, open a downloaded file by tapping it or using its menu, and Android notifications when permitted. Download size depends on available storage rather than fixed browser limits. APK files open in the standard system installer. Downloads and links from different websites and apps remain a specific beta test scenario.
- **Page tools.** Compact action grid, find on page, share, selectable search engine (Google, Yandex, DuckDuckGo), history, default-browser settings and links opened from other apps. A branded offline/error screen is available.
- **Privacy and accessibility.** Local settings, legal documents, site-data and notification controls, text scaling and font selection. A WBS account is optional. Bookmark synchronization is a separate opt-in; site icons and tab thumbnails are not uploaded to the WBS account. There is no built-in password vault.
- **Sounds.** Seven separately configurable interface cues, disabled by default. Android silent mode and Do Not Disturb are respected.
- **WBS Guards.** Blocks known advertising and tracking requests; some ads, including embedded video ads, may remain. Disable it in Settings. Installation of Chrome and Yandex extensions is not yet supported.
- **Media player.** Control supported media sessions. Background playback and fullscreen depend on the website and Android. Picture-in-picture is temporarily disabled in 0.1.15 after a real-device playback issue.
- **Updates.** Foreground GitHub checks, compact updates from a matching base, hash and signature validation, and Android installation confirmation. Missing or damaged download blocks may be retried.

## What's new in 0.1.33

- Removed fixed per-file and total download limits; the browser checks free storage.
- Long-running downloads no longer stop at a fixed overall timeout while data is arriving.
- Improved handling of slow connections. GeckoView: compact update from 0.1.32, about 3.39 MB.

### Previous version: 0.1.32

- Better retention of open pages when internet connectivity drops and recovery after renderer failure.
- Lite can use the local cache when offline.
- GeckoView: compact update from 0.1.31, about 3.39 MB.

### Previous release: 0.1.31

- Translation errors now show a compact red WBS notification with a warning icon and a Details button, without shifting the web page.
- Safe error codes and retry options help diagnose translation failures. Model-readiness failures get one bounded retry with existing network permission.

### Previous release: 0.1.30

Unified WBS selection toolbar for regular page text in GeckoView: copy, translate, configured web search, select all, find on page, share, and other apps. Lite uses a single native toolbar with search and translation. Improved short-word and acronym language detection; source and target can be changed after translation. Page actions use a compact grid, the main menu scrolls, and direct translate/find/exit/default-browser actions are available. Editable fields retain native actions.

### Previous release: 0.1.29

A new compact translation animation uses the selected language pair and browser palette. WB is pure white and S is purple on Home and in the translator. WBS branding replaces Firefox in the main translation status; Mozilla technology and required Google attribution remain acknowledged.

### Previous release: 0.1.28

Fixed normal tab restoration after updates and restarts, including the active and pinned tabs. Fixed ordinary bookmark URL query parameters in WBS synchronization, including YouTube. The 0.1.27 series also improved downloads, Android notifications and opening downloaded files.

### Previous release: 0.1.22

Fixed the bookmark sync setup crash and added support for ordinary dashboard links, supported navigation parameters and section anchors. Previously skipped bookmarks can be reviewed without turning sync off. Additions, edits and deletions of synced bookmarks are supported in both WBS account groups. Pending changes are retained on network failure; browsing history, passwords and previews are not synchronized.

### Previous release: 0.1.17

On-device page and selected-text translation, custom language picker, optional site auto-translation and return to the original page. Language models download on request. Real icons for visited sites in bookmarks and Speed Dial, plus background tab preview capture after the page loads.

### Previous release: 0.1.16

The toolbar now reacts to deliberate gestures instead of inertial scrolling or automatic layout changes. Enable the reading option in Search and navigation to reveal the hidden toolbar only from its handle.

### Previous release: 0.1.15

Fixed a crash when submitting a Home search, choosing suggestions or opening shortcuts. Reduced unnecessary tab writes and captures and improved navigation error handling. Picture-in-picture is temporarily disabled; the media player and fullscreen video remain available. Local crash diagnostics display technical termination details without sending personal data.

## Verification and limitations

Both 0.1.33 editions use the same signing certificate as 0.1.32. APK integrity and exact GeckoView reconstruction from the compact patch were verified. Large downloads have been tested at the download-engine level; physical Android testing is still needed. Automatic resumption of interrupted ordinary file downloads is not yet available. Offline caching depends on the website, and two-way bookmark editing/deletion needs further device testing. A desktop build has not yet been published.

## Help test WBS Browser

The open beta is for real Android devices. Choose Lite or GeckoView and try:

- **Navigation:** search, back navigation, links from messaging apps and ordinary or problematic websites.
- **Offline pages:** open a previously visited page, disable the connection, switch tabs and try reopening the page after restart.
- **Tabs and data:** opening, pinning, closing, restoration after restart and update; bookmarks, avatar and additions/deletions across two devices.
- **Translation:** Russian ↔ English, short-word detection, language changes, model downloads over Wi-Fi and authorized mobile data, and retry after errors.
- **Downloads:** regular files and APKs, opening from the list or menu, and Android notifications.
- **Interface:** dark and light themes, widgets, scaling, tablets, fullscreen video, smoothness and resource use.

Include the browser version and edition, phone model, Android version, reproduction steps and expected result. Attach a screenshot without personal data or local diagnostics from Settings → About. Do not send passwords, cookies or private URLs.

[Report an issue on GitHub](https://github.com/woparh/wbs-browser/issues/new/choose) · [WopBlockStudio community](https://t.me/wopblockstudio_chat) · [Download beta 0.1.33](https://github.com/woparh/wbs-browser/releases/tag/v0.1.33).

## Installation and help

Choose an edition in [Releases](https://github.com/woparh/wbs-browser/releases), check SHA-256 and install the signed APK through Android. For version 0.1.23 or newer, do not uninstall the existing browser before updating. Android cannot install the new signature over 0.1.22 or earlier: export bookmarks and back up important data before the one-time migration. Local cookies and tabs do not survive uninstallation. If something fails, include the app version, edition, device model and Android version when reporting it.

[Privacy](PRIVACY.md) · [Architecture](docs/ARCHITECTURE.md) · [Updates](docs/UPDATES.md) · [Changelog](CHANGELOG.md) · [Report an issue](https://github.com/woparh/wbs-browser/issues/new/choose)

## Project

**WopBlockStudio** · [Website](https://wopblockstudio.ru/) · [YouTube](https://www.youtube.com/@woparh) · [Telegram](https://t.me/woparh_official) · [Discord](https://discord.gg/woparh)
