# Leaf Blood 0.9.7

Windows 11 x64 · English and Russian · macOS in development

## See where your bookmarks come from

Open **Bookmarks → Map**. Every rectangle is a site. Its area reflects the number of active bookmarks on the current page. Hover for the exact count and share of the whole library. Click to browse the links, or right-click and confirm **Move to trash** to clear that host across folders. Leaf shows how many pins will leave the bar. Subdomains stay separate. Archived links, source documents and browser bookmarks stay untouched.

![Leaf bookmark map with sample data](https://raw.githubusercontent.com/nekotozoku/leaf-blood/v0.9.7/docs/blood/assets/bookmark-map.png)

## Updates in the sidebar

The installed version now sits at the bottom of the sidebar. Leaf Bar checks GitHub Releases every 12 hours and downloads a newer MSI in the background. **Update** appears beside the version after Leaf verifies the signed release manifest and the MSI checksum. Choose **Settings → General** to check now, disable checks or enable installation when Leaf windows are closed. Automatic installation is off by default.

## Choose your OpenCode Go model

**Settings → OpenCode Go → Model** offers 32 chat models. The choice applies to diary formatting, description translation and record grouping. DeepSeek V4.1 Flash stays selected by default. Availability depends on your Go account. Changing the model does not grant access to new folders.

## Upgrade

On 0.9.6 or earlier, save your work, close Leaf, back up `%LOCALAPPDATA%\LeafBlood` and run **Leaf-Blood-0.9.7-win-x64.msi** once. The existing profile is reused. Portable ZIP users update manually by extracting into a new directory. The MSI and EXE do not have Windows Authenticode signatures. Compare your first download with the SHA-256 file. Leaf reads the small update JSON automatically.

---

## Что нового в 0.9.7

**Карта закладок.** Откройте «Закладки → Карта». Чем больше активных ссылок с сайта, тем больше его прямоугольник на странице. При наведении видны число закладок и доля во всей библиотеке. Клик открывает ссылки сайта. Нажмите правой кнопкой и выберите «В корзину», чтобы убрать их сразу из всех папок. Перед подтверждением Leaf показывает домен, число ссылок и сколько из них закреплено на панели. Поддомены считаются отдельно. Архив, исходные файлы и закладки браузера остаются на месте.

**Обновления.** Внизу сайдбара видна версия Leaf. Каждые 12 часов Leaf Bar проверяет GitHub Releases и в фоне скачивает новый MSI. После проверки подписи манифеста и контрольной суммы файла рядом с версией появляется кнопка «Обновить». В «Настройки → Общие» можно проверить обновления вручную, отключить проверки или разрешить установку при закрытых окнах Leaf. По умолчанию установка требует нажатия кнопки.

**Выбор модели.** В «Настройки → OpenCode Go → Модель» доступны 32 варианта для форматирования дневника, перевода описаний и группировки записей. По умолчанию выбрана DeepSeek V4.1 Flash. Доступность зависит от аккаунта Go. Смена модели сохраняет прежние разрешения на доступ к папкам.

**Переход с 0.9.6 и более ранних версий.** Сохраните работу, закройте Leaf, сделайте копию `%LOCALAPPDATA%\LeafBlood` и один раз запустите **Leaf-Blood-0.9.7-win-x64.msi**. Профиль сохранится. ZIP обновляется вручную распаковкой в новую папку. У MSI и EXE пока нет подписи Windows Authenticode. Сверьте первую загрузку с файлом SHA-256. Файл JSON Leaf скачивает самостоятельно.
