# WBS Browser для iPhone / iPhone preview

Нативный проект SwiftUI + WebKit, основанный на интерфейсе WBS Browser Android 0.1.32. iOS 18+; без внешних библиотек. Android-релизы и механизм обновления не затронуты.

В первом исходном порте: язык и согласие при первом запуске, фирменные фоны/шрифт/иконки/звуки, цветовые темы, быстрый доступ, часы, погода по выбранному городу, поиск, обычные и приватные вкладки, сохранение обычных вкладок, закладки с импортом/экспортом HTML и история, предпросмотр вкладок, загрузки и открытие файлов, поиск на странице, перевод выделения через системный Apple Translation, настройки, WBS Guards (ограниченный список доменов), привязка WBS аккаунта и явный импорт/отправка допустимых закладок и добровольная автоматическая синхронизация добавлений/удалений с ревизиями. Приватные вкладки не сохраняются; ключ аккаунта хранится в Keychain. При сетевой ошибке вкладка остаётся, WebKit может использовать свой кеш. Страницу можно явно сохранить как PDF и открыть без сети.

**Статус:** исходный вариант для проверки, не подписанный релиз. Не подтверждены реальное устройство, совместимость сервера с новым типом iPhone, реальная автоматическая двусторонняя синхронизация удаления с сервером, полное сохранение офлайн-страниц, перевод целой страницы и iOS-обновления. Нельзя считать полной заменой Android до проверки.

## Сборка

Откройте `WBSBrowser.xcodeproj` в Xcode с iOS 18+ SDK. Для симулятора выберите iPhone и нажмите Run. GitHub Actions `iOS preview` собирает симулятор и сохраняет снимок первого запуска. Для реального iPhone нужны Apple signing/team и provisioning; симуляторный ZIP не является IPA. Для статуса по умолчанию и App Store требуется соответствующая настройка Apple.

```sh
swift test --package-path ios
xcodebuild -project ios/WBSBrowser.xcodeproj -scheme WBSBrowser -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=YES CODE_SIGN_IDENTITY=- ENABLE_DEBUG_DYLIB=NO build
```

Source preview: native SwiftUI and WKWebView, iOS 18+. Not an installable iPhone release. Simulator build and real-device validation are separate. See the Russian feature and limitation list above. The existing Android release and update feed remain unchanged.
