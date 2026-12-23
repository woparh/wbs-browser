# История версий / Changelog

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
