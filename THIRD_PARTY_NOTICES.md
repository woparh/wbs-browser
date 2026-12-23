# Сторонние компоненты / Third-party notices

WBS Browser включает или использует компоненты третьих лиц. Условия закрытого тестирования WBS не заменяют эти лицензии и не ограничивают права, предоставленные ими.

## WBS Browser — редакция GeckoView

- Компонент: `org.mozilla.geckoview:geckoview-arm64-v8a:162.0.20261218144139`.
- Лицензия: Mozilla Public License, version 2.0. Полный текст: https://www.mozilla.org/en-US/MPL/2.0/.
- Соответствующий исходный код, ревизия из официального Maven POM: https://hg.mozilla.org/releases/mozilla-release/rev/b9752a64d66f3a56ba7c6ae2811da23650f41a50.
- Проект и документация: https://geckoview.dev/.
- Сборка использует официально опубликованную библиотеку; WBS не выдаёт GeckoView за собственный движок.
- Перечень лицензий Mozilla-компонентов следует сверить с конкретным исходным деревом и встроенными уведомлениями GeckoView (включая `about:license`) перед внешним распространением.

## WBS Browser — редакция Lite (Android WebView)

Использует системный WebView, установленный на Android-устройстве. Chromium WebView не упакован внутрь Lite APK. Лицензии самого WebView поставляются его дистрибьютором; Chromium source/license: https://chromium.googlesource.com/chromium/src/+/main/LICENSE.

## Дополнительные компоненты

APK GeckoView включает AndroidX и Kotlin. Их лицензии и уведомления необходимо сохранять в рамках условий соответствующих библиотек. AndroidX: https://android.googlesource.com/platform/frameworks/support/+/androidx-main/LICENSE.txt; Kotlin: https://github.com/JetBrains/kotlin/blob/master/license/LICENSE.txt.

Названия сайтов, фавиконки и знаки сторонних сервисов являются их собственностью и используются для идентификации ссылок. Шрифт ANS, ассеты и права на их распространение относятся к отдельному перечню атрибуции, который требуется проверить до публичного релиза. Закрытое тестирование не означает предоставления лицензии на эти материалы.
