# Leaf Blood 0.9.5

Windows 11 x64 · Russian and English · macOS in development

## Leaf Bar

Drag a link from the browser onto the bar. The strip contracts toward the pointer, and the pixel drop lands when the bookmark is saved. Moving away restores the bar. With motion off, the drop target stays still. Reordering pins keeps the insertion marker. Saved and Undo appear on separate lines for five seconds.

## Bookmarks

The background checker looks for a small PNG or ICO on the site itself. It uses the same public address checks as link previews. The library and Leaf Bar share a local icon cache. Previously checked sites are filled in on subsequent background passes. A generated mark stays in place when an icon is unavailable.

Details shows the address, description and status. Open, copy and pin are immediately available. Choose More for editing, manual checks, sources and removal.

## Upgrade

Back up the profile and close Leaf. Run the per-user MSI or unpack the portable ZIP into a new directory. Both packages are unsigned. To check a download, run `Get-FileHash .\Leaf-Blood-0.9.5-win-x64.msi -Algorithm SHA256` in PowerShell and compare the result with the matching line in the `.sha256` file.
