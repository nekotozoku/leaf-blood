# Leaf Blood 0.9.11

Windows 11 x64 · English and Russian · macOS in development

## Deleted bookmarks stay deleted

Earlier versions could recreate bookmarks after you emptied Trash if the same links appeared in documents under Records. Leaf now remembers which links you permanently removed and skips them when it scans connected folders, including during a full rebuild.

- New links in your documents still appear automatically.
- You can add a previously deleted link manually. Leaf keeps it during later scans.
- Leaf saves SHA-256 fingerprints of the addresses in your local library when you empty Trash. The exclusion list contains no page titles or raw URLs. Source documents stay unchanged.

## Upgrade

Check for updates in **Settings → General** and click **Update** in the sidebar. For a manual upgrade, back up your profile, close Leaf and run **Leaf-Blood-0.9.11-win-x64.msi**. Extract the portable ZIP into a new folder.

If a bookmark already returned in an earlier version, remove it and empty Trash once after updating. Leaf never guesses which existing bookmarks to delete.

The update manifest is signed. The MSI and EXE have no Windows Authenticode signature. Verify manual downloads against the SHA-256 file.

---

## Удалённые закладки больше не возвращаются

Раньше после очистки корзины Leaf мог заново создать закладки, если находил те же ссылки в документах из «Записей». Теперь Leaf запоминает окончательно удалённые ссылки и пропускает их при сканировании подключённых папок, в том числе при полной перестройке индекса.

- Новые ссылки из документов по-прежнему добавляются автоматически.
- Удалённую ссылку можно добавить вручную. При следующих проверках она останется в библиотеке.
- При очистке корзины Leaf сохраняет в локальной базе отпечатки адресов SHA-256. В списке исключений нет названий страниц и самих адресов. Исходные документы остаются без изменений.

## Обновление

Откройте «Настройки» → «Общие», проверьте обновления и нажмите «Обновить» в боковой панели. Для ручной установки сделайте резервную копию профиля, закройте Leaf и запустите **Leaf-Blood-0.9.11-win-x64.msi**. Распакуйте переносную версию из ZIP в новую папку.

Если закладка уже вернулась в предыдущей версии, после обновления удалите её и один раз очистите корзину. Обновление не удаляет существующие закладки автоматически.

Манифест обновления подписан. У MSI и EXE нет подписи Windows Authenticode. При ручной загрузке сверьте контрольные суммы с файлом SHA-256.
