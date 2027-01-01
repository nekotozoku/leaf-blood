# Leaf Blood 0.9.24

Windows 11 x64 · English and Russian

## What's new since 0.9.15

- **Vault** stores logins and API secrets in an encrypted local file. Import from Apple Passwords CSV or unencrypted Bitwarden JSON and CSV. Review the imported entries before deleting the plaintext export. You can turn Vault off in Settings.
- **Diary** can merge selected entries into one Markdown note. OpenCode Go receives the selected dates and text when you start a merge. The original entries remain in Backups and drafts, and the calendar keeps their activity marks.
- **Leaf Bar** receives tray icons directly while Explorer is running. This release fixes tray clicks, opening a launcher result with one click and the experimental settings switch. Bookmark search reuses the index for exact matches.

## Experimental shell

**Settings → Leaf Bar → Leaf shell · experimental** replaces Explorer for the session. It requires RustyFiles and an existing `AutoRestartShell=0` setting. Finish file transfers and close Explorer folders first.

Approving the Windows administrator prompt lets Leaf temporarily stop InventorySvc, whesvc, StorSvc and DPS. Decline to leave services running. Settings shows the current count because Windows can restart a service. Press **Ctrl+Alt+F10** to restore Explorer. Leaf requests a restart for the services it stopped and leaves startup types unchanged.

## Upgrade

Exit the experimental shell before updating. Install the per-user MSI or extract the entire portable ZIP. Both use the same local profile. Check the SHA-256 list before installing. Leaf verifies the signed update manifest. The Windows packages have no Authenticode signature.

---

## Что нового с версии 0.9.15

- **Vault** хранит логины и секреты в локальном зашифрованном файле. Можно импортировать CSV из «Паролей» Apple и незашифрованные JSON и CSV из Bitwarden. Перед удалением открытого файла экспорта проверьте импортированные записи. Модуль можно отключить в настройках.
- **Дневник** позволяет объединить выбранные записи в одну заметку Markdown. При запуске слияния OpenCode Go получает выбранные даты и тексты. Исходные записи остаются в «Копиях и черновиках», а календарь сохраняет отметки активности.
- **Leaf Bar** принимает значки трея напрямую при работающем Explorer. Исправлены клики по значкам, запуск программ одним кликом из поиска и переключатель экспериментальной оболочки. Поиск по закладкам использует готовый индекс для точных совпадений.

## Экспериментальная оболочка

**Настройки → Leaf Bar → Оболочка Leaf · эксперимент** заменяет Explorer на время сеанса. Требуются RustyFiles и заранее установленный параметр `AutoRestartShell=0`. Перед включением завершите файловые операции и закройте папки Проводника.

С разрешения администратора Leaf временно останавливает InventorySvc, whesvc, StorSvc и DPS. Если отклонить запрос, службы продолжат работать. Windows может сама вернуть службу, поэтому в настройках видно, сколько служб остановлено сейчас. Нажмите **Ctrl+Alt+F10**, чтобы вернуть Explorer. При выходе Leaf запрашивает запуск остановленных им служб. Тип запуска не меняется.

## Обновление

Перед обновлением выйдите из экспериментального режима. Установите MSI для своей учётной записи или полностью распакуйте ZIP. Обе версии используют один локальный профиль. Перед установкой сверьте SHA-256. Leaf проверяет подпись манифеста обновления. У пакетов Windows нет подписи Authenticode.
