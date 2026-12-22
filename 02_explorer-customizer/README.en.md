# Windows 11 Home and Gallery Visibility Tool — Show or hide "Home" and "Gallery" in File Explorer

[日本語](./README.md) | English

> This is a translation of the Japanese [README.md](./README.md). If the two differ, the Japanese version is authoritative.

## Issue

None (no issue created)

## Purpose (Why)

The navigation pane of File Explorer in Windows 11 shows "Home" and "Gallery". For people who do not use them, they are just extra items on the way to the folder they want. This tool hides these 2 items and lets you show them again when you need them.

## What It Does (What)

### Usage

1. Right-click `Win11 Home and Gallery Delete.bat` and choose **Run as administrator**.
2. Enter a number and press `Enter`.
   * **`1`**: hide Home and Gallery
   * **`2`**: show Home and Gallery again (back to the default)
   * **`3`**: restart File Explorer (applies the change without restarting the PC)
   * **`4`**: exit

### Registry Changes

Target key: `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace\<GUID>`

| Item | GUID |
|:---|:---|
| Home | `{f874310e-b6b7-47dc-bc84-b9e6b38f5903}` |
| Gallery | `{e88865ea-0e1c-4e20-9aa6-edcd0212c87c}` |

* **Hide (`1`)**: creates each key, sets its default value to the item name (`Home` / `Gallery`, in English regardless of the display language), and writes the DWORD value `HiddenByDefault` = `1`.
* **Show (`2`)**: removes only `HiddenByDefault` and keeps the key. Removing the whole key may conflict with Windows' own automatic repair (policy carried over from earlier versions).

## Acceptance Criteria

1. **Run without admin rights**: an error is shown, the tool exits, and the registry is not changed.
2. **Choose `1`**: `HiddenByDefault` = `1` is written to each of the 2 keys. If both succeed, `[SUCCESS]` is shown; if only some succeed, `[WARNING]` with "succeeded/2" is shown.
3. **Restart File Explorer after `1`**: Home and Gallery are not shown in the navigation pane.
4. **Choose `2` while hidden**: `HiddenByDefault` is removed from the 2 keys and the keys themselves remain. If both succeed, `[SUCCESS]` is shown.
5. **Choose `2` while already shown**: items without `HiddenByDefault` are reported as "already shown" and counted as successes, and `[SUCCESS]` is shown. The registry is not changed.
6. **Restart File Explorer after `2`**: Home and Gallery are shown in the navigation pane.
7. **Choose `3`**: File Explorer restarts, and the menu returns without waiting.
8. **Enter something other than `1`–`4`**: an error is shown, and the menu returns after 2 seconds.
9. **Press `Enter` without input from the second round on**: the previous operation is not run; it is treated the same as 8.

## Constraints and Related Features

* The screens are available in Japanese and English ([Display Language](../README.en.md#display-language-japanese--english)). Screen text quoted in the acceptance criteria is what is shown in English.
* Changes take effect after File Explorer or the PC restarts.

## Change History

* 2026-12-22: Unified the spec format across the repository and removed implementation details (How). Also fixed a bug where pressing only Enter ran the previous operation again, and added acceptance criterion 9.
* 2026-12-22: Choosing `2` while the items were already shown displayed the warning "only 0/2 items were set", so items that are already shown are now treated as successes (acceptance criterion 5).
* 2026-12-22: Added Japanese and English screens so that people outside Japan can use the tool, and added the English README (`README.en.md`).
* 2026-12-22: Fixed the item name written to the keys' default value to the English `Home` / `Gallery` (previously the Japanese 「ホーム」「ギャラリー」), so that the written values do not depend on the display language.
