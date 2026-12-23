<div align="center">

# WBS Browser

**Твой интернет. Твоё пространство.**

Браузер WopBlockStudio с собственным интерфейсом Liquid Glass.<br>
Две версии для Android · Windows в разработке.

![Status](https://img.shields.io/badge/Status-Public%20alpha-8b78ff?style=flat-square)
![Android](https://img.shields.io/badge/Android-8.0%2B-3ddc84?style=flat-square)
![Windows](https://img.shields.io/badge/Windows-In%20development-64748b?style=flat-square)

**Русский** · [English](README.en.md) · [Сборки Android](https://github.com/woparh/wbs-browser/releases) · [Лицензия](LICENSE) · [Сторонние компоненты](THIRD_PARTY_NOTICES.md)

</div>

---

> [!WARNING]
> **Важно перед установкой.** WBS Browser пока находится на стадии публичного тестирования. Проверка разработчика Google ещё не завершена, поэтому Google Play Protect может показать предупреждение или заблокировать установку. Скачивайте APK только из официальных GitHub Releases и сверяйте SHA-256. Не отключайте системную защиту. Если установка блокируется, [сообщите нам об ошибке](https://github.com/woparh/wbs-browser/issues/new/choose).

## Скачать

**Текущая публичная тестовая версия:** [0.1.1](https://github.com/woparh/wbs-browser/releases/tag/v0.1.1).

| Редакция | Движок | APK | Скачать |
| --- | --- | ---: | --- |
| Lite | Системный Android WebView (Chromium) | 1,25 МиБ | [Lite APK](https://github.com/woparh/wbs-browser/releases/download/v0.1.1/WBS-Browser-Android-0.1.1-Lite.apk) |
| GeckoView | Встроенный GeckoView от Mozilla (ARM64) | 101,50 МиБ | [GeckoView APK](https://github.com/woparh/wbs-browser/releases/download/v0.1.1/WBS-Browser-Android-0.1.1-GeckoView-arm64.apk) |

Обе редакции отображаются под названием **WBS Browser**, имеют разные идентификаторы приложений и общий интерфейс. Возможности движков различаются. Lite рекомендуется для небольшого APK, GeckoView — если нужен встроенный движок. Сборки доступны для открытого alpha-тестирования.

## Интерфейс

<p align="center">
  <img src="docs/screenshots/home.png" width="216" alt="WBS Browser home screen"> &nbsp;
  <img src="docs/screenshots/menu.png" width="216" alt="Glass menu"> &nbsp;
  <img src="docs/screenshots/fullscreen.png" width="216" alt="Fullscreen with hidden toolbar">
</p>

<div align="center">Главная · Меню Liquid Glass · Полноэкранный режим</div>

Реальные скриншоты Android 9, не макеты. [Сведения о скриншотах и дополнительные QA-кадры](docs/screenshots/README.md).

## Возможности текущей alpha

- **Liquid Glass**: прозрачные градиентные поверхности, палитры, формы, собственные фоны и выбор гарнитуры.
- **Табло**: быстрый доступ к сайтам, добавление, перемещение и удаление пользовательских ярлыков; WBS закреплён.
- **Вкладки**: новые вкладки рядом с текущей, поиск по карточкам, закрепление и восстановление недавно закрытой.
- **Навигация**: компактная панель, полноэкранный режим, автоскрытие и возвращение управления.
- **Закладки**: локальное сохранение, импорт/экспорт HTML и изменение порядка.
- **Персонализация**: Work / Game / Lite, поиск параметров и настройка виджетов.

- **Обновления**: проверка новых версий GitHub, окно с размером и описанием, установка по подтверждению Android. GeckoView с alpha.7 получает компактные обновления. Начиная с 0.1.1 браузер сохраняет исправные блоки и автоматически докачивает повреждённые или недостающие. Первое ручное скачивание APK через сторонний браузер не контролируется WBS.

Патч GeckoView ARM64 alpha.7 → 0.1.1 занял 132 КБ вместо 106,4 МБ (−99,88% трафика). В Android 9 x86 QA проверена установка синтетической следующей версии с сохранением данных после повторной загрузки повреждённого блока и обрыва. Установка предыдущей alpha.7 подтверждена на физическом Android 14 ARM64; 0.1.1 на физическом ARM64 ещё проверяется.

## Проверки

Отладочные APK, Android 8.0 и новее. Контрольные SHA-256 указаны в [примечании к выпуску](https://github.com/woparh/wbs-browser/releases/tag/v0.1.1). Пройдено 49 проверок модели. В Android 9 проверены совместная установка Lite и GeckoView x86 QA, реальная загрузка тестовых веб-страниц, сохранение незавершённого текста при переключении вкладок Lite, подтверждение внешних ссылок и скрытие/возврат панели. Физическое ARM64-устройство и все сайты ещё не проверены.

<details>
<summary>Скриншоты функциональных проверок</summary>

<p align="center">
  <img src="docs/screenshots/tabs-qa.png" width="216" alt="Две соседние вкладки на тестовой странице">
  <img src="docs/screenshots/geckoview-qa.png" width="216" alt="Локальный тест GeckoView">
</p>

Страницы синтетические и локальные, без пользовательских данных. Подробности версий — в [описании скриншотов](docs/screenshots/README.md).

</details>

## Установка

1. Откройте **Releases** и выберите нужную редакцию.
2. Сверьте версию и SHA-256.
3. Установите APK на совместимый Android. При необходимости Android запросит разрешение на установку из выбранного источника.

Не переносите единственную копию важных данных в тестовую сборку. Это публичная alpha, не стабильный выпуск. Синхронизация аккаунтов и Windows-версия в разработке. Документация доступна на двух языках; это не подтверждает полную локализацию самого интерфейса.

## Документация проекта

[Архитектура](docs/ARCHITECTURE.md) · [Обновления](docs/UPDATES.md) · [История версий](CHANGELOG.md) · [Сообщить об ошибке](https://github.com/woparh/wbs-browser/issues/new/choose)

Установка GeckoView на Android 14 ARM64 подтверждена реальным тестом. Совместимость с другими устройствами пока проверяется.

## Windows

Разрабатывается отдельно. Установщик и исходники ПК будут добавлены после проверки и согласования выпуска.

## Проект и контакты

**WopBlockStudio** · [Сайт](https://wopblockstudio.ru/) · [YouTube](https://www.youtube.com/@woparh) · [Telegram](https://t.me/woparh_official)

© 2026 WopBlockStudio / Андрей Храпов (Woparh). Права на собственные материалы защищены. Сторонние компоненты остаются под их отдельными лицензиями.
