# Конфиденциальность / Privacy — WBS Browser

**Версия описания / Description version:** 0.1.12.

## Русский

### Обычный просмотр
WBS Browser — браузер WopBlockStudio. Для просмотра сайтов аккаунт не нужен. История, открытые вкладки, настройки, загрузки, выбранные обои, cookies и кэш сайтов хранятся на устройстве. Посещаемые сайты и поисковые системы получают запросы, которые вы им направляете. Подсказки при вводе адреса или поискового запроса формируются на устройстве из локальных закладок, истории и Табло; незавершённый запрос не отправляется за подсказками. В редакции GeckoView для некоторых посещённых HTTPS-сайтов браузер запрашивает значок по адресу /favicon.ico на этом же сайте без cookies и HTTP-аутентификации. Значки сохраняются только в оперативной памяти. В GeckoView настройка «Фон предыдущей страницы» по умолчанию использует уменьшенный кадр обычного сайта только в оперативной памяти для анимации перехода. Кадр не сохраняется в файлы, не передаётся по сети и не используется в приватных вкладках, на распознанных чувствительных адресах или в режиме экономии. Настройку можно отключить. Фильтр адресов не гарантирует, что содержимое обычного сайта несекретно.

### Аккаунт и синхронизация закладок
Вход выполняется на официальном сайте WopBlockStudio: приложение не просит ваш пароль и не копирует сеанс сайта. Синхронизация по умолчанию выключена. Если включить её отдельно, в аккаунте автоматически сохраняются только обычные закладки, которые вы сами сохранили, в группах «Телефон» и «Компьютер». Адреса и названия закладок могут содержать личные сведения. Ссылки, распознанные фильтром как чувствительные, не синхронизируются; фильтр не гарантирует конфиденциальность. Изменения ранее синхронизированных закладок могут передаваться между устройствами. Независимые локальные закладки не заменяются автоматически.
История, открытые и приватные вкладки, содержимое страниц, запросы форм, кэш, cookies и пароли не передаются в аккаунт. Серверу необходимы связь с аккаунтом и устройством, срок действия доступа, адреса и названия закладок и версия данных. Синхронизацию можно выключить, а устройство — отключить. Отключение устройства не удаляет локальные закладки; удаление приложения не отзывает серверный доступ автоматически. Данные прежней синхронизации вкладок не преобразуются в закладки и не передаются новым приложением. Существовавшие серверные данные вкладок сохраняются до явного удаления владельцем через прежнюю страницу управления: https://wopblockstudio.ru/ru/browser/api/v1/pair/confirm/. Новый доступ к закладкам требует отдельного подтверждения привязки.

При открытии меню или карточки подключённого аккаунта браузер запрашивает у WopBlockStudio публичный ник, ссылку на профиль и доступную аватарку. Они используются только для отображения в памяти приложения; аватарка загружается с официального сайта без передачи ключа доступа.

### Внешние сервисы
GitHub получает запросы проверки обновлений и счётчика звёзд; установка требует выбора пользователя и проверки пакета. Для погоды Open-Meteo получает заданный город и округлённые координаты выбранного города. GPS не используется. Поисковые запросы направляются выбранному поисковику. Сетевые сервисы получают технические сведения соединения, включая IP-адрес. Браузер не обещает анонимность.

### Пароли и данные сайтов
При автозаполнении HTTPS-страниц действует выбранный поставщик Android. WBS Browser не создаёт собственное хранилище паролей. Управляйте историей, закладками, данными сайтов и доступом в настройках. Политики посещаемых сайтов и поставщиков применяются отдельно.

### Вопросы и запросы о данных
support@wopblockstudio.ru. Не отправляйте пароли или коды доступа по электронной почте. Сведения о сроках хранения и порядке реализации прав на данные уточняются в действующей политике сайта WopBlockStudio, доступной по адресу https://wopblockstudio.ru/ru/info/privacy/.

## English

### Ordinary browsing
WBS Browser is a WopBlockStudio browser. Ordinary browsing does not require an account. History, open tabs, settings, downloads, chosen wallpapers, site cookies and cache are stored on your device. Websites and search providers receive the requests you send them. Address and search suggestions are generated on the device from local bookmarks, history and Speed Dial; partially typed text is not sent to suggestion providers. In the GeckoView edition, the browser may request /favicon.ico from the same visited HTTPS site without cookies or HTTP authentication. Icons are retained only in memory. In GeckoView, the Previous page background setting is enabled by default and uses a downsampled frame of a regular site in memory only for the transition animation. It is not saved to files or sent over the network, and is not used in private tabs, on detected sensitive addresses or in resource-saving mode. You can turn it off. The URL filter cannot guarantee that regular site content is not sensitive.

### Account and bookmark sync
Sign-in takes place on the official WopBlockStudio website; the app neither asks for your password nor copies the website session. Sync is off by default. If separately enabled, only regular bookmarks you explicitly save are automatically stored in your WBS account in Phone and Computer groups. Bookmark titles and addresses may reveal personal information. Addresses identified as sensitive by the filter are excluded from sync; the filter cannot guarantee confidentiality. Changes to previously synchronized bookmarks may propagate between devices. Independent local bookmarks are not automatically replaced.
History, open/private tabs, page contents, form entries, cache, cookies and passwords are not uploaded to the account. The server requires account/device association, access validity, bookmark titles and addresses and revision information. You can turn off sync and disconnect a device. Disconnecting does not remove local bookmarks; clearing the app does not automatically revoke server-side access. Earlier tab-sync data are not converted into bookmarks or transmitted by the new app. Existing server-side tab data remain until the account owner expressly clears them using the previous management page: https://wopblockstudio.ru/en/browser/api/v1/pair/confirm/. New bookmark access requires a separate pairing confirmation.

When you open the menu or linked account card, the browser requests your public nickname, profile link and available avatar from WopBlockStudio. They are used for in-memory display only; the avatar is retrieved from the official website without sending the access token.

### Network services
GitHub receives update and repository star-count requests. Installing updates requires your choice and package verification. Open-Meteo receives your chosen city and its rounded coordinates for weather; GPS is not used. Search terms go to your selected search provider. Network services receive connection metadata including IP address. Anonymity is not promised.

### Passwords and site data
HTTPS autofill uses your selected Android provider. WBS Browser has no own password vault. Manage browsing history, bookmarks, site data and access in settings. Separate website/provider policies apply.

### Data enquiries
support@wopblockstudio.ru. Never send passwords or access codes by email. See the current WopBlockStudio policy for retention and data-rights information: https://wopblockstudio.ru/en/info/privacy/.
