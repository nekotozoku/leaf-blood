<p align="center">
  <img src="docs/blood/assets/cover.svg" width="100%" alt="Leaf · Blood Edition — One bar for sites, notes and apps.">
</p>

<p align="center">
  <strong>WINDOWS 11 x64 &nbsp; / &nbsp; 0.9.5 &nbsp; / &nbsp; BLOOD 0.0.25</strong>
</p>

<p align="center">
  <strong>English</strong> &nbsp; / &nbsp; <a href="README.ru.md">Русский</a> &nbsp; · &nbsp;
  <a href="docs/blood/assets/leaf-in-motion.mp4">Film</a> &nbsp; · &nbsp;
  <a href="#start">Install</a> &nbsp; · &nbsp;
  <a href="#library">Library</a> &nbsp; · &nbsp;
  <a href="#privacy">Privacy</a> &nbsp; · &nbsp;
  <a href="docs/blood/BUILD.md">Build</a>
</p>

<p align="center">
  <a href="https://github.com/nekotozoku/leaf-blood/releases/download/v0.9.5/Leaf-Blood-0.9.5-win-x64.msi"><strong>Windows installer</strong></a> &nbsp; · &nbsp;
  <a href="https://github.com/nekotozoku/leaf-blood/releases/download/v0.9.5/Leaf-Blood-0.9.5-win-x64.zip">Portable ZIP</a> &nbsp; · &nbsp;
  <a href="https://github.com/nekotozoku/leaf-blood/releases/download/v0.9.5/Leaf-Blood-0.9.5-win-x64.sha256">SHA-256</a>
  <br><sub>macOS version in development</sub>
</p>

**Leaf puts your bookmarks on the Windows desktop.** Drag a site out of Brave and pin it to Leaf Bar. Close the browser. The site is still one click away.

The same bar opens a daily Markdown note, searches installed apps and keeps your project folders within reach. No browser extension or account required.

<p align="center">
  <a href="docs/blood/assets/leaf-in-motion.mp4"><img src="docs/blood/assets/link-drop.gif" width="100%" alt="Leaf Bar folds into a pool of red pixels as a link drops in"></a>
  <br>
  <a href="docs/blood/assets/leaf-in-motion.mp4"><strong>Leaf in Motion</strong></a> &nbsp; / &nbsp; 00:38 &nbsp; / &nbsp; 1080p &nbsp; / &nbsp; MP4
  <br><sub>Leaf 0.9.5 with sample data. The bar and keyboard sequences are illustrated.</sub>
</p>

<a id="start"></a>

## First minute

1. **Start Leaf.** Run the per-user `Leaf-Blood-0.9.5-win-x64.msi` or extract the entire portable ZIP and open `Leaf.exe`. Both packages are unsigned and use the same local profile. [Build from source](docs/blood/BUILD.md) · [Upgrade notes](docs/blood/RELEASE-0.9.5.en.md#upgrade)
2. **Pin a site.** Drop a URL on the bar. Click the red leaf, find the saved site and click the bookmark icon on its row. Drag pins to reorder them. Unpinning keeps the bookmark.
3. **Make the bar yours.** Press `F7`, open **Bar** and turn on **Start with Windows** if you want it at sign-in. Choose the visible tools, the number of tray icons and whether to hide the Windows taskbar. Select **Apply**.

In **Appearance**, choose English or Russian, set icon colors and shapes, or turn off motion. Leaf Sans includes Latin and Cyrillic. [Download the 5120 × 1440 wallpaper](docs/blood/assets/leaf-blood-5120x1440.png).

### Two shortcuts you can turn on independently

![Win opens local app search. Caps Lock switches between English and Russian while preserving case.](docs/blood/assets/shortcuts.gif)

**Win** opens or closes the launcher. Type an app name, even in the wrong keyboard layout. Press `Enter` to run it or `Ctrl+P` to pin it. Drag tiles to reorder them. Windows key combinations still work. You can also right-click the leaf and choose **Find apps**.

**Caps Lock** switches the keyboard layout once per press, even when held down. Your letter case stays the same.

<a id="library"></a>

## Three views of your work

### 01 &nbsp; / &nbsp; Bookmarks

**Drag a link from your browser.** The bar folds into a pool of red pixels. Release the link to watch the drop land. Changed your mind? Move off the bar or choose **Undo** within five seconds of saving.

Once Leaf checks a site, its favicon appears in the library and on pinned shortcuts. If no suitable PNG or ICO is available, Leaf keeps the pixel icon. **Details** lets you open, copy or pin the link. Choose **More** to edit it, see its sources or run another check.

Press `F6` to import a Brave Bookmarks file, browser HTML, a Safari export or a Leaf backup. Review folders and duplicates before saving. The initial scan reads files locally. You can undo the latest import for items that haven’t changed.

Leaf recognizes common tracking parameters, GitHub repository aliases and YouTube share links. Merged links retain their sources. Video timestamps and named anchors stay distinct.

![Pinned sites and project links in the Windows bookmark library](docs/blood/assets/bookmarks-095.png)

**Settings → Data → Recheck all bookmarks** starts a fresh pass. Follow progress in Bookmarks or Settings. After two HTTP 404 or 410 responses, a page moves to Archive. Restore a page to keep it out of automatic archiving.

### 02 &nbsp; / &nbsp; Diary

![From a quick note to the timeline and Markdown editor](docs/blood/assets/quick-note.gif)

Press `Ctrl+Alt+L` or click the pencil. **A URL by itself becomes a bookmark.** Add words and you get a diary entry, with the option to save the link separately. Click the pencil again to save and close. Leaf tidies lists and checkboxes locally.

The quick note and the full editor share one Markdown file per day. Use `Ctrl+Enter` to save, then `Ctrl+F` in Timeline to search. The more you write, the richer the red on that day’s square. Click a date to jump to it, then open a card to edit the full entry.

![Timeline with an activity calendar and short daily previews](docs/blood/assets/timeline-094.png)

[See the full editor](docs/blood/assets/diary-094.png)

### 03 &nbsp; / &nbsp; Records

Press `F9` and choose a folder, or drop an Obsidian vault into Records. Browse nested folders, search document text and follow wiki links. External sites appear in **Bookmarks → From Records**. Imported files stay separate from the diary.

![Records showing design and research folders with document counts](docs/blood/assets/records-094.png)

**Edit** opens a Markdown or plain text file. `Ctrl+S` writes to the original UTF-8 file and keeps a backup in `backups/records`. Leaf preserves leading Markdown properties and checks for changes on disk before saving. You can disconnect a folder without deleting its files or bookmarks.

[Icon and theme settings](docs/blood/assets/appearance-094.png)

<details>
<summary><strong>More controls on Leaf Bar</strong></summary>

| Control | Action |
| --- | --- |
| Right-click the leaf | Open a section, Control Panel or Task Manager |
| This PC and Console | Browse drives or start CMD, PowerShell or Windows Terminal |
| Camera and chain | Capture a region as PNG and copy its local file link. Shift-click the chain to open the image |
| Tray count | Show hidden icons. Right-click a supported icon for the app’s menu |
| `Ctrl+Alt+B` | Bring the bar to display 1 and select a pin |
| `Ctrl+K` | Focus library search |
| `Ctrl+Shift+C` / `Ctrl+Shift+P` | Copy the selected link or toggle its pin |
| `F10` / `F11` / `F12` | Open the daily note, restore the main window on display 1, or open backups and drafts |

</details>

<a id="privacy"></a>

## What stays on your PC

The Windows profile lives in `%LOCALAPPDATA%\LeafBlood`. **Profile files are unencrypted.** Close the bar and all Leaf windows before copying the folder. Back up connected documents separately. Keep profiles, keys, screenshots and exports private.

| Feature | How Leaf uses data |
| --- | --- |
| Local search and folder indexing | Searches run locally. The bar can watch folders while the library is closed. Launcher queries are not stored. |
| Link previews | Leaf contacts eligible public sites for status, metadata and favicons, and the GitHub API for repository descriptions. You can disable background checks in Data. |
| Optional OpenCode Go | AI format sends the current note, including names and timestamps, and applies the digest in one click. Undo with `Ctrl+Z`. Translation sends public descriptions. Grouping sends titles and excerpts from enabled folders. Leaf stores the API key in the OS credential store. |
| Phone access | Starting a session opens a time-limited local web client. Tailscale Serve needs separate setup. |

## Under the hood

Leaf renders visible rows, loads document details on demand and reuses the bar between visual changes. The [Windows renderer patch](blood/engine/blood-ui-win.patch) sizes Direct3D 12 uploads per frame and transfers changed glyph rows. It retains triple buffering and the original animation timing. The [build script](blood/engine/build-windows.ps1) works in a temporary workspace and leaves the shared SDK cache intact.

**The macOS version is in development.** Windows 11 x64 is available now. Safari and Dock integration still need validation on Apple Silicon.

[Build instructions](docs/blood/BUILD.md) · [Release notes for 0.9.5](docs/blood/RELEASE-0.9.5.en.md)
