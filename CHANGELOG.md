# История версий / Changelog

## [0.1.33](https://github.com/woparh/wbs-browser/releases/tag/v0.1.33) — 28 декабря 2026

- Убраны фиксированные ограничения на размер файла и общий объём загрузок.
- Длительное скачивание не прерывается по общему времени, пока поступают данные.
- Улучшена обработка медленного соединения и проверка свободного места.
- GeckoView: компактный патч с 0.1.32 около 3,39 МБ.

### English

- Removed fixed per-file and total download limits.
- Active transfers no longer stop at a fixed overall timeout.
- Improved handling of slow connections and available storage checks.
- GeckoView: compact update from 0.1.32, about 3.39 MB.

---

## [0.1.32](https://github.com/woparh/wbs-browser/releases/tag/v0.1.32) — 26 декабря 2026

- Улучшено сохранение открытой страницы при обрыве связи и восстановление вкладки после сбоя движка.
- Lite: работа с локальным кешем ранее загруженных страниц без сети.
- GeckoView: компактный патч с 0.1.31 около 3,39 МБ.

### English

- Improved behavior when a connection drops and tab recovery after renderer failures.
- Lite can use the local cache when offline.
- GeckoView: compact update from 0.1.31, about 3.39 MB.

---

## 0.1.3 — 23 декабря 2026

- Компактное меню с фирменным объёмным логотипом.
- Обновлённый вертикальный менеджер вкладок.
- Новые палитры, галерея фонов и регулировка непрозрачности.
- Вкладки, закрепления и настройки сохраняются при обновлении.
- GeckoView: обновление с 0.1.2 занимает около 1,95 МБ.

### English

- Compact menu with the official WBS logo.
- Redesigned vertical tab manager.
- New palettes, wallpaper gallery and adjustable glass opacity.
- Tabs, pins and settings are retained on update.
- GeckoView: verified 1.95 MB incremental update from 0.1.2.

---

## 0.1.2 — 23 декабря 2026

- Сохранение списка обычных вкладок при перезапуске и обновлении, с возможностью отключения.
- Карточки вкладок, поиск, закрытие свайпом, отмена закрытия и защита закреплённых вкладок.
- Новое меню, 12 палитр, галерея фонов и отключаемый снег.
- История посещений и отдельная очистка cookies и кэша.
- Обе сборки без режима отладки. Компактный патч GeckoView с 0.1.1 — 6,25 МБ вместо 104,97 МБ.

### English

- Optional restoration of ordinary tab addresses across restarts and upgrades.
- Tab cards, search, swipe closing, undo and pinned-tab protection.
- New menu, twelve palettes, wallpaper gallery and optional snow.
- Browsing history and confirmed cookie/cache clearing.
- Non-debuggable builds and a 6.25 MB GeckoView patch from 0.1.1 rather than 104.97 MB.

---

## 0.1.1 — 23 декабря 2026

- Браузер загружает обновления проверяемыми блоками и сохраняет уже полученные исправные части.
- При обрыве связи или повреждении загружаются только нужные блоки; повторный трафик ограничен.
- Компактное обновление GeckoView с alpha.7 занимает около 132 КБ вместо 106,4 МБ. Установка подтверждается Android.
- В начале документации добавлено предупреждение о незавершённой проверке разработчика Google.

Новый механизм докачки используется при обновлениях после установки 0.1.1. Первое скачивание APK через сторонний браузер WBS не контролирует.

### English

- Downloads updates in verified blocks and preserves valid data.
- Resumes after interruptions and retries corrupted blocks with a bounded data budget.
- The compact GeckoView update from alpha.7 is about 132 KB rather than 106.4 MB. Android confirms installation.
- Added a prominent Google developer-verification warning.

Verified resumption is available for future updates after 0.1.1 is installed; external browsers' first APK downloads are outside WBS control.

---

## 0.1.0-alpha.7 — 23 декабря 2026

- Добавили поддержку компактных обновлений большой версии GeckoView. Патч в проверке занял 209 КБ вместо 106,5 МБ.
- При недоступности компактной загрузки браузер предлагает полный APK и ждёт отдельного согласия.
- Обновление проверяет исходный файл, восстановленный APK, подпись и свободное место перед установкой.

Переход с alpha.6 выполняется один раз полным APK; затем совместимые обновления могут быть компактными. Lite по-прежнему скачивает маленький полный APK. Размер будущих патчей зависит от изменений.

### English

- Added compact update support for GeckoView. A measured patch was 209 KB instead of 106.5 MB.
- Full downloads require a separate confirmation if a compact update is unavailable.
- The updater verifies the installed base, reconstructed APK, signature and disk space.

Upgrade from alpha.6 once using the full APK; future compatible updates can be compact. Lite continues using its small full APK. Patch size depends on what changes.

---

## 0.1.0-alpha.6 — 23 декабря 2026

- Добавили окно обновления с размером и понятным описанием изменений.
- Браузер проверяет новые версии при запуске, возвращении и каждые 15 минут, пока открыт.
- Обновление можно отложить; перед установкой проверяются файл и подпись. Подтверждение Android остаётся за пользователем.

Первый переход с alpha.5 на alpha.6 выполняется вручную. Дельта-обновления ещё не включены.

### English

- Added an update dialog with download size and readable release notes.
- Checks on startup, resume, and every 15 minutes while the browser is open.
- Updates can be postponed; the APK and signature are verified and Android asks the user to confirm installation.

The first upgrade from alpha.5 to alpha.6 is manual. Delta updates are not enabled yet.

---

## 0.1.0-alpha.5 — 23 декабря 2026

- Появились две версии WBS Browser: маленькая Lite и со встроенным GeckoView.
- Переделаны главная страница и стеклянные плашки, ярлыки Табло и панель навигации.
- Добавлены полноэкранный режим, скрытие панели и кнопка её возврата.
- Вкладки можно найти, переключить и закрепить; Lite сохраняет введённый текст при переключении.
- Обновлены настройки тем, виджетов и закладок.

Это тестовый выпуск. GeckoView ARM64 ещё проходит проверку установки на реальных телефонах.

---

### English

- Two editions: lightweight Lite and bundled GeckoView.
- Updated home screen, glass UI, speed dial, and compact navigation.
- Added fullscreen and hide/reveal toolbar controls.
- Search and switch tabs; Lite preserves unsaved input when switching tabs in the tested scenarios.
- Updated theme, widgets and bookmark controls.

This is an alpha release; physical ARM64 GeckoView installation is still being verified.
