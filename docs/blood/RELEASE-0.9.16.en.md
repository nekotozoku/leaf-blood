# Leaf Blood 0.9.16

Windows 11 x64 · English and Russian

## Optional Leaf desktop

Open **Settings → Leaf Bar → Leaf shell · experimental** to replace Explorer for the current session. Leaf draws the wallpaper, hosts the tray and opens RustyFiles with **Win+E**. The switch is off by default. It requires RustyFiles and an existing `AutoRestartShell=0` setting. Finish file operations and close Explorer windows first.

Approving the separate Windows elevation prompt lets Leaf temporarily stop InventorySvc, whesvc, DPS and StorSvc. Declining keeps the new shell running with the services unchanged. To exit, right-click the Leaf logo and choose **Restore Windows** or press **Ctrl+Alt+F10**. Leaf restarts Explorer and the services it stopped.

The tray now reports icon positions and forwards double clicks. The bar also releases its previous screen reservation when Explorer announces a new taskbar. This prevents a recurring “No room for bar” warning.

## Upgrade

Back up your profile, close Leaf and run `Leaf-Blood-0.9.16-win-x64.msi`. For a portable installation, extract the ZIP into a new folder. Check the SHA-256 list before installing. The MSI and EXE lack Windows Authenticode signatures.

---

## Рабочий стол Leaf

Включите **Настройки → Leaf Bar → Оболочка Leaf · эксперимент**, чтобы заменить Explorer до конца сеанса. Leaf показывает собственные обои, принимает значки трея и открывает RustyFiles по **Win+E**. По умолчанию режим выключен. Для запуска нужны RustyFiles и уже отключённый автоперезапуск Explorer (`AutoRestartShell=0`). Сначала завершите файловые операции и закройте окна Проводника.

Если подтвердить запрос прав администратора, Leaf временно остановит InventorySvc, whesvc, DPS и StorSvc. При отказе продолжит работать только замена оболочки. Для выхода нажмите правой кнопкой по логотипу Leaf и выберите **Вернуть Windows** или нажмите **Ctrl+Alt+F10**. Leaf вернёт Explorer и запустит остановленные службы.

Трей теперь сообщает программам координаты значков и передаёт двойные щелчки. После перезапуска Explorer панель освобождает ранее занятое место перед повторной регистрацией. Это устраняет повторяющееся предупреждение «Нет места для панели».

## Обновление

Сделайте резервную копию профиля, закройте Leaf и запустите `Leaf-Blood-0.9.16-win-x64.msi`. Переносную версию распакуйте из ZIP в новую папку. Перед установкой сверьте SHA-256. У MSI и EXE нет подписи Windows Authenticode.
