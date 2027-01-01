<p align="center">
  <img src="docs/blood/assets/cover.svg" width="100%" alt="Leaf · Blood Edition — One bar for sites, notes and apps.">
</p>

<p align="center">
  <strong>WINDOWS 11 x64 &nbsp; / &nbsp; 0.9.24 &nbsp; / &nbsp; BLOOD 0.0.25</strong>
</p>

<p align="center">
  <strong>English</strong> &nbsp; / &nbsp; <a href="README.ru.md">Русский</a> &nbsp; · &nbsp;
  <a href="#film">Film</a> &nbsp; · &nbsp;
  <a href="#bar">Leaf Bar</a> &nbsp; · &nbsp;
  <a href="#launcher">Launcher</a> &nbsp; · &nbsp;
  <a href="#library">Library</a> &nbsp; · &nbsp;
  <a href="#ai">AI</a> &nbsp; · &nbsp;
  <a href="#start">Install</a> &nbsp; · &nbsp;
  <a href="#privacy">Privacy</a>
</p>

<p align="center">
  <a href="https://github.com/nekotozoku/leaf-blood/releases/download/v0.9.24/Leaf-Blood-0.9.24-win-x64.msi"><strong>Windows installer</strong></a> &nbsp; · &nbsp;
  <a href="https://github.com/nekotozoku/leaf-blood/releases/download/v0.9.24/Leaf-Blood-0.9.24-win-x64.zip">Portable ZIP</a> &nbsp; · &nbsp;
  <a href="https://github.com/nekotozoku/leaf-blood/releases/download/v0.9.24/Leaf-Blood-0.9.24-win-x64.sha256">SHA-256</a> &nbsp; · &nbsp;
  <a href="https://github.com/nekotozoku/leaf-blood/releases/latest">All releases</a>
  <br><sub>macOS version in development</sub>
</p>

**Leaf Bar brings bookmarks, quick notes and an app launcher to your Windows desktop.** Drop a link from your browser, search for an app or open today’s note. No browser extension or Leaf account required.

Search your Obsidian vault locally. Connect [OpenCode Go](#ai) to turn chats into Markdown notes, translate site descriptions and group documents by topic.

<a id="film"></a>

https://github.com/user-attachments/assets/7317b3e4-82f8-47f0-88de-5670d42adfbd

<p align="center"><sub>Leaf in Motion &nbsp; / &nbsp; 00:44 &nbsp; / &nbsp; 1080p &nbsp; · &nbsp; Leaf Bar, the app launcher and AI formatting with sample data. Interactions are illustrated.</sub></p>

<a id="start"></a>

## First minute

1. **Start Leaf.** Run the per-user `Leaf-Blood-0.9.24-win-x64.msi` or extract the entire portable ZIP and open `Leaf.exe`. Both packages share your local profile. Check the SHA-256 file before installing. The Windows builds have no Authenticode signature. [Build from source](docs/blood/BUILD.md) · [Upgrade notes](docs/blood/RELEASE-0.9.24.en.md#upgrade)
2. **Pin a site.** Drop a URL on the bar. Click the red leaf, find the saved site and click the bookmark icon on its row. Drag pins to reorder them. Unpinning keeps the bookmark.
3. **Set up startup and the bar.** Press `F7` and open **General**. To launch Leaf at sign-in, enable **Start with Windows** and select **Apply**. Under **Leaf Bar**, choose your tools, visible tray icon count and Windows taskbar behavior.
4. **Tray icons.** Leaf receives icons directly by default while Explorer stays running. Change their visibility in **Settings → Leaf Bar → Tray icons**. **Leaf shell · experimental** replaces Explorer for the session. Approving the Windows administrator prompt lets Leaf temporarily stop up to four services. Decline to replace only Explorer. Press **Ctrl+Alt+F10** to restore Windows.

**Updates.** Leaf Bar checks GitHub every 12 hours. After download, release signature and MSI checksum verification, **Update** appears beside your version at the bottom of the sidebar. Use **Settings → General** to check now, disable checks or allow installation with all Leaf windows closed. Portable ZIP updates are manual.

<a id="bar"></a>

## Leaf Bar

**Drag a link from your browser.** The bar folds into a pool of red pixels. Release the link to watch the drop land. Changed your mind? Move off the bar or choose **Undo** within five seconds of saving.

![Leaf Bar catching a link and confirming the save](docs/blood/assets/link-drop.gif)

Pinned sites stay within reach after you close the browser. The same bar lets you switch windows, open tray menus, capture part of the screen and launch your preferred terminal.

In **Settings → Screenshots**, choose the destination folder, PNG or JPEG and what to copy. Leaf copies the image by default. You can copy a path or local link instead, or keep the current clipboard contents.

Use **Settings → Library** to manage connected folders and turn Bookmarks, Diary and Records on or off independently.

<a id="launcher"></a>

## App launcher

Open **Settings → Launcher** and enable **Open with Win**. Tap `Win` to search and tap it again to close. Windows shortcuts still work.

Choose 4, 6 or 8 results and open the launcher on the primary display or under the pointer. Toggle the opening animation, skipped-letter matching and keyboard layout correction independently. Clearing recent launches keeps pinned apps.

![Win opens app search and Caps Lock switches the keyboard layout](docs/blood/assets/shortcuts.gif)

Type part of an app name and press `Enter`. Leaf recognizes the other keyboard layout too. Typing `еукьштфд` with a Russian layout still finds Terminal.

| Action | In the launcher |
| --- | --- |
| Pin or unpin an app | `Ctrl+P` or right-click its shortcut |
| Open one of the first nine pins | `Alt` and a number from `1` to `9` |
| Reorder shortcuts | Drag a tile |
| Switch between pins and results | `Tab` |
| Clear the query, then close the launcher | `Esc` |

Enable **Switch language with Caps Lock** in **Settings → Hotkeys**. Holding the key switches layouts once. To turn off uppercase mode, right-click the language indicator and choose **Reset Caps Lock**.

<a id="library"></a>

## Three views of your work

### 01 &nbsp; / &nbsp; Bookmarks

Open **Map** to see which sites account for the most bookmarks. Hover over a tile for its count and share. Click to browse, or right-click to move every active bookmark from that host to trash across folders. Check the host and pin count before confirming. Subdomains are separate.

![Bookmark map with sample data](docs/blood/assets/bookmark-map.png)

Switch between a site map, a list with descriptions and a desktop-style icon grid. Leaf remembers your list or grid preference. Checked sites use their favicons in the library and on the bar. A pixel icon fills in if the site has no suitable PNG or ICO.

Click the **plus beside Sections** and drag a bookmark into the new section. Drop it on **All bookmarks** to unfile it. Open a section and click the pencil to rename or delete it. Your bookmarks stay in the library.

Drag a bookmark onto **Leaf Bar** or **On bar** to pin it. Use refresh to check the page and update its description and favicon, or the bin to move it to Trash. Right-click a title or icon to edit the bookmark or see its sources.

Press `F6` to import a Brave Bookmarks file, browser HTML, a Safari export or a Leaf backup. Review folders and duplicates before saving. The initial scan reads files locally. You can undo the latest import for items that haven’t changed. **From browser** collects active browser imports, including links merged with existing bookmarks.

Leaf recognizes common tracking parameters, GitHub repository aliases and YouTube share links. Merged links retain their sources. Video timestamps and named anchors stay distinct.

![Pinned sites and project links in the Windows bookmark library](docs/blood/assets/bookmarks-095.png)

**Settings → Library → Recheck all bookmarks** starts a fresh pass. Follow progress in Bookmarks or Settings. After two 404 or 410 responses, the link moves to **Trash** alongside manually deleted bookmarks. Restore individual links or empty the bin. Leaf shows the count before you confirm permanent deletion.

### 02 &nbsp; / &nbsp; Diary

![From a quick note to the timeline and Markdown editor](docs/blood/assets/quick-note.gif)

Press `Ctrl+Alt+L` or click the pencil. **A URL by itself becomes a bookmark.** Add words and you get a diary entry, with the option to save the link separately. Click the pencil again to save and close. Leaf tidies lists and checkboxes locally.

Open **Today** to continue the note you started in Leaf Bar. Both editors share one Markdown file per day. The open editor picks up saved changes from the bar when you have no unsaved edits. Click **Title** beside the icon to name the day; the title is stored in the first Markdown line. Use `Ctrl+Enter` to save, then `Ctrl+F` in Timeline to search. The more you write, the richer the red on that day’s square. Click a date to jump to it, then open a card to edit the full entry.

![Timeline with an activity calendar and short daily previews](docs/blood/assets/timeline-094.png)

### 03 &nbsp; / &nbsp; Records

Press `F9` and choose a folder, or drop an Obsidian vault into Records. Browse nested folders, search document text and follow wiki links. Switch between folder, alphabetical and recent order; sorting does not move files. External sites appear in **Bookmarks → From Records**. Imported files stay separate from the diary.

![Records showing design and research folders with document counts](docs/blood/assets/records-094.png)

Search in Records and the diary timeline shows matching passages on the cards. Click a Markdown or plain text file to open the editor with preview and AI formatting. `Ctrl+S` writes to the original UTF-8 file and keeps a backup in `backups/records`. Leaf preserves leading Markdown properties and checks for changes on disk before saving. You can disconnect a folder without deleting its files or bookmarks.

**Emptying Trash** keeps deleted bookmarks out of future folder scans. Leaf stores local fingerprints of the addresses for this purpose. You can still add a link manually.

**Deleting a record moves the original file** to `.trash` in the connected folder. Use **Restore** to undo the last move. Diary entries deleted from the timeline are saved as drafts under **Backups** (`F12`).

<a id="ai"></a>

## AI in Leaf · OpenCode Go

Paste a conversation into the diary and click **AI format**. The result separates decisions, tasks and open questions. The three messages in the film become a decision and a task with a deadline.

> **Cover design**<br>
> Use the dark cover.<br>
> Export the print PDF by Friday.

AI removes repeated messages, sender labels and chat timestamps while keeping deadlines and useful links. For regular notes it applies Markdown formatting and preserves your voice. The result replaces the draft immediately. `Ctrl+Z` restores the original.

![Diary editor with AI format, a heading and a task list](docs/blood/assets/diary-094.png)

**Set up AI.** Copy your OpenCode Go key, press `F7` and choose **OpenCode Go → Paste key**. Choose **Model** to switch between 32 chat models for formatting, translation and grouping. The default is DeepSeek V4.1 Flash. Remove the key from the clipboard after connecting. Two background features have separate controls.

- **Website description translation** translates descriptions of checked bookmarks into your interface language.
- **Group records automatically** finds shared topics across selected folders, including Obsidian vaults. Select folders and choose **Allow grouping**. Your files stay where they are. Do not enable online grouping for confidential material.

**What leaves your PC.** Formatting sends the note or record text to OpenCode Go before names and timestamps are removed. Merging diary entries sends the selected dates and text to OpenCode Go. Translation sends the site description. Grouping sends titles and excerpts from approved folders. Requests use your OpenCode Go quota. Search, imports, editing and link checks work without an AI key.

## Appearance and wallpaper

Open **Appearance** to choose English or Russian, customize icon shapes and colors or turn off motion. The bundled Leaf Sans typeface supports Latin and Cyrillic.

![Theme, icon and animation controls](docs/blood/assets/appearance-094.png)

Both packages include the **5120 × 1440** Blood ultrawide wallpaper. Press `F7` and choose **Wallpaper → Set wallpaper**. Restoring the previous background needs the original image file.

![Blood wallpaper with a crimson pixel wave on black](docs/blood/assets/leaf-blood-5120x1440.png)

<details>
<summary><strong>More controls on Leaf Bar</strong></summary>

| Control | Action |
| --- | --- |
| Right-click the leaf | Open a section, Control Panel or Task Manager |
| This PC and Console | Browse drives or start CMD, PowerShell or Windows Terminal |
| Camera and chain | Select a region and paste the image with `Ctrl+V`. Click the chain to copy a local link or Shift-click to open the file |
| Tray count | Show hidden icons. Right-click a supported icon for the app’s menu |
| `Ctrl+Alt+B` | Bring the bar to display 1 and select a pin |
| `Ctrl+K` | Focus library search |
| `Ctrl+Shift+C` / `Ctrl+Shift+P` | Copy the selected link or toggle its pin |
| `F10` / `F11` / `F12` | Open the daily note, restore the main window on display 1, or open backups and drafts |

</details>

<a id="privacy"></a>

## What stays on your PC

The Windows profile lives in `%LOCALAPPDATA%\LeafBlood`. **General profile files are unencrypted**, except the optional Vault (`vault.leaf`), which is encrypted locally with AES-256-GCM (using an OS Credential Manager key by default or an optional Argon2id master password). Close the bar and all Leaf windows before copying the folder. Back up connected documents separately. Keep profiles, keys, screenshots and exports private.

| Feature | How Leaf uses data |
| --- | --- |
| Vault | Stores logins, API keys and secrets locally in an AES-256-GCM encrypted `vault.leaf` file. Supports offline imports from macOS Passwords CSV and Bitwarden JSON/CSV. Can be disabled in **Settings → Vault**. |
| Local search and folder indexing | Search runs locally. Leaf does not store launcher queries. You can turn off or clear the local history of recent launches. |
| Link previews | Leaf contacts eligible public sites for status, metadata and favicons, and the GitHub API for repository descriptions. You can disable background checks in Data. |
| OpenCode Go | The key stays in the OS credential store. [What the AI service receives](#ai) |
| Phone access | Starting a session opens a time-limited local web client. Tailscale Serve needs separate setup. |

## Under the hood

Leaf renders visible rows, loads document details on demand and reuses the bar between visual changes. The [Windows renderer patch](blood/engine/blood-ui-win.patch) sizes Direct3D 12 uploads per frame and transfers changed glyph rows. It retains triple buffering and the original animation timing. The [build script](blood/engine/build-windows.ps1) works in a temporary workspace and leaves the shared SDK cache intact.

**The macOS version is in development.** Windows 11 x64 is available now. Safari and Dock integration still need validation on Apple Silicon.

[Build instructions](docs/blood/BUILD.md) · [Release notes for 0.9.24](docs/blood/RELEASE-0.9.24.en.md)

## License

Leaf Blood is distributed under the [MIT License](LICENSE). See the [Blood license notice](blood/THIRD-PARTY-Blood.txt) for the underlying toolkit.
