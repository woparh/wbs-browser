# Конфиденциальность / Privacy — WBS Browser

**Версия описания:** 0.1.2.

## Русский

WBS Browser — независимый браузер WopBlockStudio. Для основной работы не требуется создание аккаунта WBS. Мы не просим доступ к SMS, контактам, уведомлениям или специальным возможностям Android. Приложение использует интернет для посещения выбранных вами сайтов и получения обновлений.

### Данные на устройстве

Настройки, оформление, закладки, история обычных посещений и сохранённый список вкладок хранятся локально. Сохранение обычных вкладок можно выключить; содержимое незаполненных или незавершённых форм не является частью сохраняемого списка вкладок. Адреса с распознанными секретными параметрами пропускаются, но фильтрация эвристическая: обычные адреса, в том числе поисковые запросы, могут сохраняться. Режим приватного просмотра пока не реализован. Выбранные изображения используются локально в качестве фона. Посещённые сайты могут сохранять cookies и иные данные по своим правилам.

### Сеть

Переходы по ссылкам отправляют запросы выбранным вами сайтам. Поисковые запросы передаются выбранной поисковой системе (Яндекс, Google или DuckDuckGo). В зависимости от редакции используются системный Android WebView либо Mozilla GeckoView; их сетевое поведение и настройки могут отличаться. Прочие сайты и их сервисы имеют собственные политики конфиденциальности.

При запуске или использовании приложения браузер проверяет наличие выпуска в официальном репозитории GitHub. После вашего согласия он загружает файлы обновления с GitHub; перед установкой проверяются хеши, подпись и версия. GitHub получает обычные сетевые сведения, необходимые для обслуживания запроса. Для обновлений не используются пароли ваших сайтов. Приложение не обещает анонимность сети или отсутствие запросов со стороны движка или открытого сайта.

### Управление данными

В настройках можно отключить сохранение обычных вкладок, а в истории очистить локальный список посещений. Закладки управляются отдельно. Очистка cookies и кэша может завершить входы на сайтах; открытые страницы могут создать данные снова. Сброс данных приложения средствами Android удаляет локальные пользовательские данные браузера. Не передавайте пароли, cookies, ключи или персональные данные в публичные отчёты об ошибках.

Вопросы: https://wopblockstudio.ru/ · https://github.com/woparh/wbs-browser/issues/new/choose (для несекретных обращений).

## English

WBS Browser is an independent WopBlockStudio browser. A WBS account is not required for ordinary browsing. We do not request SMS, contacts, notification-listener or Android accessibility permissions. The app uses the internet to visit sites you choose and check for updates.

Settings, appearance, bookmarks, ordinary browsing history and the saved list of tabs are stored locally. You can turn off ordinary tab restoration. Unsaved form contents are not part of the saved tab list. Addresses with recognized sensitive parameters are skipped, but filtering is heuristic: ordinary URLs, including search terms, may still be saved. A private browsing mode is not yet provided. Chosen wallpaper images are used locally. Visited sites may store cookies and other site data under their own practices.

Navigation contacts sites you choose. Search terms are sent to the selected search provider (Yandex, Google or DuckDuckGo). The editions use either the system Android WebView or Mozilla GeckoView; their network behavior and settings may differ. Sites and associated services have their own privacy policies.

When the browser starts or is in use, it checks the official GitHub repository for releases. After your selection, update data is downloaded from GitHub and verified before Android confirms installation. GitHub receives ordinary network metadata for those requests. Your site passwords are not used by the updater. This app does not promise network anonymity or absence of communication by the engine or visited sites.

You can disable ordinary tab restoration, clear the local browsing history and manage bookmarks separately. Clearing cookies and cache may sign you out; open pages may recreate data. Clearing app storage in Android removes locally stored browser data. Do not include passwords, cookies, signing keys or private data in public issue reports.

Questions: https://wopblockstudio.ru/ · https://github.com/woparh/wbs-browser/issues/new/choose (non-sensitive issues only).
