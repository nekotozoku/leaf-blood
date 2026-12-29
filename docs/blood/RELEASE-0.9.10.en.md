# Leaf Blood 0.9.10

Windows 11 x64 · English and Russian · macOS in development

## Faster bookmarks and recoverable deletions

- **Scroll over any bookmark.** The mouse wheel works directly over cards in both list and grid views. The grid renders only the rows near the viewport.
- **Open large libraries sooner.** Leaf loads the first page while a background task counts bookmarks by section. The sidebar reuses the saved counts on subsequent launches.
- **Refresh a site.** Leaf follows redirects to the destination page and replaces the generated icon when it finds a supported favicon. The new icon appears without restarting Leaf.
- **Delete a day from the timeline.** Confirm the date before removing the entry. Leaf saves a recovery draft under **Backups** (`F12`).
- **Delete a record.** After confirmation, Leaf moves the **original file** to `.trash` at the root of the connected folder. Click **Restore** to undo the last move.
- The Blood Edition badge now fits on two lines. Three-digit page numbers display in full.

## Upgrade

In installed versions 0.9.7–0.9.9, check for updates under **Settings → General**, then click **Update** next to the version in the sidebar. For a manual upgrade, back up your profile, close Leaf and run **Leaf-Blood-0.9.10-win-x64.msi**. Extract the portable ZIP into a new folder.

The update manifest is signed. The MSI and EXE have no Windows Authenticode signature. Verify manual downloads against the SHA-256 file.

---

## Быстрые закладки и восстановление записей

- **Прокрутка поверх карточек.** Колесо мыши работает прямо на закладках в списке и сетке. В сетке Leaf отрисовывает только строки рядом с видимой областью.
- **Быстрее открываются большие библиотеки.** Leaf показывает первую страницу, пока в фоне идёт подсчёт закладок по разделам. При следующем запуске боковая панель использует сохранённые значения.
- **Обновление сайта.** Leaf проходит перенаправления до конечной страницы. Если находит фавиконку в поддерживаемом формате, она заменяет сгенерированный значок без перезапуска приложения.
- **Удаление из таймлайна.** Перед удалением дневниковой записи Leaf просит подтвердить дату и сохраняет черновик для восстановления в разделе «Копии и черновики» (`F12`).
- **Удаление из «Записей».** После подтверждения Leaf перемещает **исходный файл** в `.trash` в корне подключённой папки. Кнопка «Вернуть» отменяет последнее перемещение.
- Чип Blood Edition теперь помещается в две строки. Трёхзначные номера страниц отображаются целиком.

## Обновление

В установленных версиях 0.9.7–0.9.9 откройте «Настройки» → «Общие», проверьте обновления и нажмите «Обновить» рядом с версией в боковой панели. Для ручной установки сделайте резервную копию профиля, закройте Leaf и запустите **Leaf-Blood-0.9.10-win-x64.msi**. Распакуйте переносную версию из ZIP в новую папку.

Манифест обновления подписан. У MSI и EXE нет подписи Windows Authenticode. При ручной загрузке сверьте контрольные суммы с файлом SHA-256.
